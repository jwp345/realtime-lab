"""Temporary per-run tracefs events on x86-64 WSL 5.15. Only lab netns records."""
from contextlib import contextmanager
import os
from pathlib import Path
import platform
import re

from btf import Types

ROOT = Path('/sys/kernel/tracing')


def read(types, path, reg='%di', fmt='u32'):
    return '+{}({}):{}'.format(types.offset(path), reg, fmt)


def plan(t):
    common = {
        'w': read(t, 'sock.sk_wmem_queued'),
        'limit': read(t, 'sock.sk_sndbuf'),
        'mss': read(t, 'tcp_sock.mss_cache'),
        'maxwin': read(t, 'tcp_sock.max_window'),
        'qlen': read(t, 'sock.sk_write_queue.qlen'),
    }
    skb = {key: read(t, 'sk_buff.' + key, '%si')
           for key in ('len', 'data_len', 'truesize', 'end')}
    rx = {'r': read(t, 'sock.sk_backlog.rmem_alloc.counter'),
          'rb': read(t, 'sock.sk_rcvbuf'),
          'rxq': read(t, 'sock.sk_receive_queue.qlen')}
    return {
        'send': ('tcp_sendmsg_locked', dict(common, request='%dx:u64')),
        'empty': ('tcp_skb_entail', {**common, **skb}),
        'waitmem': ('sk_stream_wait_memory', common),
        'check': ('tcp_check_space', common),
        'push': ('tcp_push', dict(common, goal='%r8:u32')),
        'sent': ('tcp_event_new_data_sent', {**common, **skb}),
        'rx': ('tcp_queue_rcv', {**rx, **skb}),
    }


@contextmanager
def trace(events):
    if platform.machine() != 'x86_64' or not platform.release().startswith('5.15.'):
        raise RuntimeError('Check ABI and probe signatures before using a different kernel')
    t = Types()
    ns = os.stat('/proc/self/ns/net').st_ino
    if ns == os.stat('/proc/1/ns/net').st_ino:
        raise RuntimeError('Run in a fresh network namespace')
    name = 'rtlab_' + str(os.getpid())
    inst = ROOT / 'instances' / name
    inst.mkdir()
    registered = []
    enabled = []
    def define(line):
        fd = os.open(ROOT / 'kprobe_events', os.O_WRONLY | os.O_APPEND)
        try:
            os.write(fd, (line + '\n').encode())
        finally:
            os.close(fd)
    try:
        (inst / 'tracing_on').write_text('0')
        ptr = '+{}(%di)'.format(t.offset('sock.__sk_common.skc_net.net'))
        namespace = read(t, 'net.ns.inum', ptr)
        port = read(t, 'sock.__sk_common.skc_num', fmt='u16')
        for label, (sym, args) in events(t).items():
            fields = dict(ns=namespace, port=port, **args)
            define('p:{}/{} {} '.format(name, label, sym) +
                   ' '.join(k+'='+v for k, v in fields.items()))
            registered.append(label)
            p = inst / 'events' / name / label
            (p / 'filter').write_text(f'ns == {ns} && (port == 9001 || port == 20003)')
            (p / 'enable').write_text('1')
            enabled.append(p)
        (inst / 'tracing_on').write_text('1')
        rows = []
        yield t, rows
        (inst / 'tracing_on').write_text('0')
        for line in (inst / 'trace').read_text().splitlines():
            match = re.search(r' (\w+): .*?ns=\d+ (port=.*)', line)
            if match:
                rows.append((match[1], {k: int(v) for k, v in re.findall(r'(\w+)=(\d+)', match[2])}))
        if not rows:
            raise RuntimeError('No matching events')
    finally:
        for p in reversed(enabled):
            (p / 'enable').write_text('0')
        inst.rmdir()
        for label in reversed(registered):
            define('-:{}/{}'.format(name, label))
