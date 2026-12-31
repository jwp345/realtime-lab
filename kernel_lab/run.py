"""Run the original Netty/Go 03-B pair and capture the first second only."""
import os
from pathlib import Path
import platform
import re
import select
import socket
import subprocess as sp
import time

from probes import plan, trace


def ready(proc):
    for line in proc.stdout:
        if ' READY' in line:
            return
    raise RuntimeError('Netty startup failed')


def sample(events, rcv=8192, size=131072):
    env = dict(os.environ, TRIAL='03-B', LAB_RCVBUF=str(rcv))
    env.pop('MEASURE_RTT', None)
    server = sp.Popen(['java', '-Xmx128m', '-XX:MaxDirectMemorySize=128m',
                       '-Djava.net.preferIPv4Stack=true', '-cp',
                       'server/build/install/server/lib/*', 'lab.server.Pressure'],
                      stdout=sp.PIPE, text=True, env=env)
    client = None
    try:
        ready(server)
        with trace(events) as (btf, rows):
            client = sp.Popen(['bin/pressure'], stdout=sp.PIPE, text=True, env=env)
            time.sleep(1.10)
            sockets = sp.check_output(['ss', '-ntmi', 'sport = :20003 or dport = :20003'], text=True)
        stdout, _ = client.communicate(timeout=16)
        assert client.returncode == 0 and 'bytes read ' + str(size) in stdout
        time.sleep(.1)
    finally:
        for proc in (client, server):
            if proc and proc.poll() is None:
                proc.terminate()
                proc.wait(timeout=5)
    print(platform.release(), 'SO_RCVBUF request', rcv)
    print('cacheline', Path('/sys/devices/system/cpu/cpu0/cache/index0/coherency_line_size').read_text().strip(),
          'sizeof(sk_buff)', btf.size('sk_buff'), 'sizeof(skb_shared_info)', btf.size('skb_shared_info'))
    print('tcp_adv_win_scale', Path('/proc/sys/net/ipv4/tcp_adv_win_scale').read_text().strip())
    for line in sockets.splitlines():
        print(line.strip())
    print(stdout.strip())
    log = server.stdout.read()
    print(log.strip())
    assert 'future success=true' in log
    return rows, log


def show(label, values):
    print(label, *[f'{key}={value}' for key, value in values.items()])


def retry_control():
    # Separate socket pair: distinguish poll readiness from a direct write.
    with socket.socket() as listener, socket.socket() as peer:
        listener.setsockopt(socket.SOL_SOCKET, socket.SO_SNDBUF, 8192)
        listener.bind(('127.0.0.1', 0))
        listener.listen()
        peer.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 8192)
        peer.connect(listener.getsockname())
        with listener.accept()[0] as sender:
            sender.setblocking(False)
            total = 0
            while total < 131072:
                try:
                    total += sender.send(bytes(131072 - total))
                except BlockingIOError:
                    break
            time.sleep(.3)
            print('control accepted', total, 'writable', bool(select.select([], [sender], [], 0)[1]))
            for phase in ('before', 'after'):
                snap = sp.check_output(['ss', '-Hntm', 'sport = :' + str(listener.getsockname()[1])], text=True)
                print(phase, 'Send-Q', snap.split()[2], re.search(r'skmem:\(.*?\)', snap)[0])
                if phase == 'before':
                    try:
                        print('forced nonblocking retry accepted', sender.send(bytes(4096)))
                    except BlockingIOError:
                        print('forced nonblocking retry EAGAIN')


if __name__ == '__main__':
    recorded, server_log = sample(plan)
    for label, values in recorded:
        show(label, values)
    empty = [v for k, v in recorded if k == 'empty']
    rx = [v for k, v in recorded if k == 'rx']
    assert empty and rx and 'remaining=' in server_log
    assert all(x['truesize'] == 1280 and x['end'] == 704 for x in empty)
    assert all(x['truesize'] - x['len'] == 1280 for x in rx)
    requests = [v['request'] for k, v in recorded if k == 'send']
    assert int(re.search(r'progress=(\d+)', server_log)[1]) == 4096 * len(empty)
    print('requests', requests, 'inferred writes', [a-b for a,b in zip(requests,requests[1:])])
    print('PASS: empty allocation and incoming payload accounting')
    retry_control()
