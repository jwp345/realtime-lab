"""03-M. Read both terms of __tcp_set_rto and the requested expiry."""
from contextlib import contextmanager
import gzip
import os
import socket
import subprocess as sp
import sys
import time

from kind import capture, headers, drain
from probes import trace, read
from run import ready


@contextmanager
def pressure():
    env = dict(os.environ, TRIAL='03-B', LAB_RCVBUF='8192')
    env.pop('MEASURE_RTT', None)
    server = sp.Popen(['java', '-Xmx128m', '-Djava.net.preferIPv4Stack=true',
                       '-cp', 'server/build/install/server/lib/*', 'lab.server.Pressure'],
                      stdout=sp.PIPE, text=True, env=env)
    try:
        ready(server)
        with socket.socket() as peer:
            peer.settimeout(8)
            peer.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 8192)
            peer.bind(('127.0.0.1', 20003))
            yield peer
    finally:
        server.terminate()
        server.wait(timeout=5)


def points(t):
    return {'timer': ('tcp_send_probe0', {
        'srtt8': read(t, 'tcp_sock.srtt_us'), 'var': read(t, 'tcp_sock.rttvar_us'),
        'rto': read(t, 'inet_connection_sock.icsk_rto'),
        'backoff': read(t, 'inet_connection_sock.icsk_backoff', fmt='u8'),
        'expiry': read(t, 'inet_connection_sock.icsk_timeout', fmt='u64'),
        'wnd': read(t, 'tcp_sock.snd_wnd')})}


def run():
    with gzip.open('/proc/config.gz', 'rt') as f:
        assert 'CONFIG_HZ=100\n' in f.readlines()
    with pressure() as peer:
        with trace(points) as (_, rows), capture() as cap:
            peer.connect(('127.0.0.1', 9001))
            time.sleep(3.95)
            drain(peer, 8192)
            time.sleep(.52)
            pkts = list(headers(cap))
        drain(peer, 131072-8192)
    probes = []
    zero = {}
    for ts, src, seq, ack, flags, win, size in pkts:
        if src == 20003 and win == 0:
            zero.setdefault(ack-1, ts)
        if src == 9001 and not size:
            assert flags == 16 and seq in zero
            probes.append((seq, ts))
    events = [v for _, v in rows if v['port'] == 9001]
    assert len(events) == len(probes)
    assert [s for s,_ in probes] == [8192]*4 + [16384]
    print('trial', sys.argv[1], 'HZ=100')
    print('seq backoff srtt8 srtt_us rttvar_us sum_us calc_ticks rto_ticks delay_ticks expiry_mod8 wheel_extra rearm_extra gap_ms')
    prev = dict(zero)
    for i, ((seq, ts), v) in enumerate(zip(probes, events)):
        srtt = v['srtt8'] >> 3
        total = srtt + v['var']
        ticks = (total + 9999)//10000
        assert ticks == v['rto'] and v['wnd'] == 0
        delay = max(ticks, 20) << v['backoff']
        assert delay < 504
        quantum = 1 if delay < 63 else 8
        extra = quantum - v['expiry'] % quantum
        rearm = '-'
        if i+1 < len(events) and probes[i+1][0] == seq:
            nxt = events[i+1]
            rearm = nxt['expiry'] - (max(nxt['rto'], 20) << nxt['backoff']) - v['expiry']
        print(seq, v['backoff'], v['srtt8'], srtt, v['var'], total, ticks, v['rto'],
              delay, v['expiry'] % 8, extra, rearm, f'{(ts-prev[seq])/1e6:.3f}')
        prev[seq] = ts
    assert [v['backoff'] for v in events] == [0, 1, 2, 3, 0]
    print('PASS bytes=131072')


if __name__ == '__main__':
    run()
