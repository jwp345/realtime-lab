"""03-I. One isolated IPv4 loopback connection, short reads and one lost update."""
import gzip
import os
import re
import socket
import struct
import subprocess as sp
import sys
import time
from contextlib import contextmanager
from pathlib import Path

from probes import read, trace
from run import ready, show


def points(t):
    return {
        'probe': ('tcp_send_probe0', {
            'backoff': read(t, 'inet_connection_sock.icsk_backoff', fmt='u8'),
            'rto_ticks': read(t, 'inet_connection_sock.icsk_rto'),
            'outstanding': read(t, 'tcp_sock.packets_out'),
            'wnd': read(t, 'tcp_sock.snd_wnd')}),
        'cleanup': ('tcp_cleanup_rbuf', {
            'copied': '%si:u32', 'r': read(t, 'sock.sk_backlog.rmem_alloc.counter'),
            'queue': read(t, 'sock.sk_receive_queue.qlen'),
            'wnd': read(t, 'tcp_sock.rcv_wnd')})
    }


@contextmanager
def gate(loss):
    if not loss:
        yield
        return
    rule = 'INPUT -i lo -p tcp --sport 20003 --dport 9001 --tcp-flags ALL ACK -j DROP'.split()
    sp.run(['iptables', '-A', *rule], check=True)
    try:
        yield
        time.sleep(.07)
        counts = sp.check_output(['iptables', '-nvxL', 'INPUT'], text=True)
        dropped = sum(int(line.split()[0]) for line in counts.splitlines() if 'DROP' in line)
        print('INPUT dropped ACKs', dropped)
        assert dropped == 1
    finally:
        sp.run(['iptables', '-D', *rule], check=True)


def packets(capture):
    # Linux x86-64 SO_TIMESTAMPNS. Only decode TCP headers, no payload output.
    while True:
        try:
            buf, aux, _, _ = capture.recvmsg(80, 128)
        except BlockingIOError:
            break
        ihl = (buf[0] & 15) * 4
        if buf[9] != 6:
            continue
        src, dst, seq, ack, offset, flags, win = struct.unpack_from('!HHIIBBH', buf, ihl)
        if {src, dst} != {9001, 20003}:
            continue
        sec, ns = struct.unpack('ll', next(d for level, kind, d in aux
                                          if level == socket.SOL_SOCKET and kind == 35))
        length = int.from_bytes(buf[2:4], 'big') - ihl - (offset >> 4) * 4
        if flags & 2 and src == 9001:
            initial = seq
        if not flags & 2:
            serial = ((seq if src == 9001 else ack) - initial) % (1 << 32)
            yield sec + ns / 1e9, src, serial, win, length


def report_saved(pkt, start, when, amount, loss, rows):
    zero = next(t for t, port, _, win, _ in pkt if port == 20003 and win == 0)
    probes, updates, resumed = [], [], []
    for stamp, src, serial, win, size in pkt:
        if stamp < zero:
            continue
        ms = (stamp - zero) * 1000
        if src == 20003:
            print(f'+{ms:.3f} ms ACK={serial} window={win}')
            if win and stamp >= start:
                updates.append(ms)
        elif not size:
            print(f'+{ms:.3f} ms probe seq={serial} len=0')
            probes.append(ms)
        else:
            print(f'+{ms:.3f} ms data seq={serial} len={size}')
            resumed.append(ms)
    print(f'read({amount}) at +{(start-zero)*1000:.3f}..{(when-zero)*1000:.3f} ms')
    timers = [v for k, v in rows if k == 'probe' and v['port'] == 9001]
    for k, v in rows:
        if (k == 'probe' and v['port'] == 9001) or (k == 'cleanup' and v['port'] == 20003 and v['copied']):
            show(k, v)
    # Limit the interval comparison to the original pause. Reading only part
    # of the stream can immediately start a second persist episode.
    initial = [p for p in probes if not resumed or p < resumed[0]]
    print('initial probe gaps ms:', [round(b-a, 3) for a,b in zip([0]+initial,initial)])
    assert initial and [v['backoff'] for v in timers[:len(initial)]] == list(range(len(initial)))
    assert any(k == 'cleanup' and v['copied'] == amount for k,v in rows)
    assert bool(resumed) == bool(updates) == (amount >= 4096)
    if loss:
        assert updates[0] < initial[-1] < updates[1] < resumed[0]
    if resumed:
        print(f'first update to resumed data ms={resumed[0]-updates[0]:.3f}')


def trial(case):
    loss = case == 'lost'
    amount = 8192 if loss else int(case)
    with gzip.open('/proc/config.gz', 'rt') as f:
        hz = int(re.search(r'^CONFIG_HZ=(\d+)$', f.read(), re.M)[1])
    print('trial', case, 'HZ', hz, 'invalid_ratelimit_ms',
          Path('/proc/sys/net/ipv4/tcp_invalid_ratelimit').read_text().strip())
    env = dict(os.environ, TRIAL='03-B')
    env.pop('MEASURE_RTT', None)
    server = sp.Popen(['java', '-Xmx128m', '-Djava.net.preferIPv4Stack=true',
                       '-cp', 'server/build/install/server/lib/*', 'lab.server.Pressure'],
                      stdout=sp.PIPE, text=True, env=env)
    try:
        ready(server)
        with socket.socket() as peer:
            with trace(points) as (_, rows):
                peer.settimeout(8)
                peer.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 8192)
                peer.bind(('127.0.0.1', 20003))
                with socket.socket(socket.AF_PACKET, socket.SOCK_DGRAM, socket.htons(0x0800)) as capture:
                    capture.bind(('lo', 0x0800))
                    capture.setsockopt(socket.SOL_SOCKET, 35, 1)
                    capture.setblocking(False)
                    peer.connect(('127.0.0.1', 9001))
                    time.sleep(2 if amount == 8192 else .45)
                    with gate(loss):
                        start = time.time()
                        received = peer.recv(amount)
                        when = time.time()
                    assert len(received) == amount
                    time.sleep(1.62 if loss else .16)
                    saved = list(packets(capture))
                    lines = Path('/proc/net/netstat').read_text().splitlines()
                    counters = dict(zip(lines[0].split(), lines[1].split()))
                    print('TCPACKSkippedSeq', counters['TCPACKSkippedSeq'])
            # Stop kernel recording before the full drain.
            report_saved(saved, start, when, amount, loss, rows)
            while len(received) < 131072:
                block = peer.recv(131072)
                assert block
                received += block
            assert received == bytes(131072)
            print('PASS: verified 131072 bytes')
    finally:
        server.terminate()
        server.wait(timeout=5)


if __name__ == '__main__':
    trial(sys.argv[1])
