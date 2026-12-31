"""Trace just the lab JVM. Keep only the server socket and its selector events."""
from pathlib import Path
import re
import socket
import subprocess as sp
import sys
import tempfile
import time

from run import ready
from probes import plan, trace


def points(types):
    all_points = plan(types)
    return {'send': all_points['send'], 'waitmem': all_points['waitmem'],
            'space': ('sk_stream_write_space', all_points['waitmem'][1])}


def measure(spin, size, directory):
    prefix = str(directory / 'thread')
    cmd = ['timeout', '30', 'strace', '-ff', '-ttt', '-T', '-yy', '-s', '4', '-o', prefix,
           '-e', 'trace=write,epoll_ctl,epoll_wait,epoll_pwait',
           'java', '-Djava.net.preferIPv4Stack=true', '-Xmx128m',
           '-cp', 'server/build/probe/*', 'lab.probe.WriteReadiness', str(spin), str(size)]
    events = []
    with sp.Popen(cmd, stdout=sp.PIPE, text=True) as proc:
        ready(proc)
        with trace(points) as (_, rows), socket.socket() as peer:
            peer.settimeout(10)
            peer.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 8192)
            peer.bind(('127.0.0.1', 20003))
            peer.connect(('127.0.0.1', 9001))
            time.sleep(1.2)
            events.append((time.time_ns() // 1000, 'peer recv begins'))
            data = bytearray()
            while len(data) < size:
                block = peer.recv(size-len(data))
                assert block
                data.extend(block)
            assert data == bytes(size)
            events.append((time.time_ns() // 1000, 'peer verified ' + str(size)))
            time.sleep(.15)
        output, _ = proc.communicate(timeout=15)
        assert proc.returncode == 0
    for line in output.splitlines():
        stamp, event = line.split(' ',1)
        events.append((int(stamp), event))
    for path in directory.glob('thread.*'):
        lines = path.read_text().splitlines()
        if not any('write(' in l and ':9001->' in l for l in lines):
            continue
        for line in lines:
            if ':9001->' in line or ('epoll_wait(' in line and 'EPOLLOUT' in line):
                stamp, call = line.split(' ',1)
                if 'EPOLL_CTL_DEL' in call:
                    continue
                call = re.sub(r'u64=\d+', 'u64=omitted', call)
                call = re.sub(r'"[^"]*"\.\.\.', '<buffer>', call)
                micros = int(stamp.replace('.', ''))
                if call.startswith('epoll_wait'):
                    duration = float(re.search(r'<([0-9.]+)>$', call)[1])
                    micros += round(duration * 1e6)
                events.append((micros,call))
    events.sort()
    print('spin',spin,'bytes',size)
    start = next(t for t, e in events if e.startswith('before '))
    for stamp, event in events:
        print(f'{stamp-start:+d} us',event)
    print('kernel entry order (server only):')
    for label, v in rows:
        if v['port'] == 9001:
            print(label, 'w', v['w'], 'limit', v['limit'], 'qlen', v['qlen'],
                  'request', v.get('request', '-'))
    assert any('EAGAIN' in e for _,e in events)
    assert any(e.startswith('epoll_wait') for _,e in events)
    assert any('EPOLL_CTL_MOD' in e and 'EPOLLOUT' in e for _,e in events)
    assert any('EPOLL_CTL_MOD' in e and 'EPOLLOUT' not in e for _,e in events)
    assert any('opWrite=true writable=' + str(size < 65536).lower() in e for _,e in events)
    assert '/forceFlush' in output
    assert 'success=true' in output
    writes = [e for _,e in events if e.startswith('write(')]
    counts = [int(re.search(r' = (-?\d+)', e)[1]) for e in writes]
    assert sum(n for n in counts if n > 0) == size
    before_read = [e for t,e in events if t < next(x for x,v in events if v == 'peer recv begins')]
    assert sum('EAGAIN' in e for e in before_read) == 1
    assert sum(e.startswith('enter#') for e in before_read) == (3 if spin == 1 else 1)
    assert len([v for k,v in rows if k == 'send' and v['port'] == 9001]) == len(writes)
    print('PASS')


with tempfile.TemporaryDirectory() as tmp:
    measure(*map(int,sys.argv[1].split(':')), Path(tmp))
