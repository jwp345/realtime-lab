"""03-N. Change only the isolated netns out-of-window ACK limit."""
import os
from pathlib import Path
import sys
import time

from kind import capture, counters, drain, headers
from probes import trace, read
from rto import pressure


def points(t):
    return {'probe': ('tcp_send_probe0', {}),
            'reply': ('tcp_send_dupack', {'window': read(t, 'tcp_sock.rcv_wnd')})}


def run(limit):
    if os.stat('/proc/self/ns/net').st_ino == os.stat('/proc/1/ns/net').st_ino:
        raise RuntimeError('fresh netns required')
    if limit not in (0, 100, 500, 1000, 1500):
        raise ValueError(limit)
    path = Path('/proc/sys/net/ipv4/tcp_invalid_ratelimit')
    original = path.read_text()
    try:
        path.write_text(str(limit))
        assert int(path.read_text()) == limit
        with pressure() as peer:
            with trace(points) as (_, rows), capture() as cap:
                before = counters()
                peer.connect(('127.0.0.1', 9001))
                time.sleep(4)
                pkts = list(headers(cap))
                after = counters()
            drain(peer, 131072)
    finally:
        path.write_text(original)
    start = next(ts for ts,s,_,a,_,w,_ in pkts if s == 20003 and a == 8193 and w == 0)
    sent, replies = [], []
    for ts, src, seq, ack, flags, win, size in pkts:
        if ts <= start:
            continue
        assert flags == 16 and size == 0
        if src == 9001:
            assert seq == 8192
            sent.append(ts)
            replies.append(None)
        else:
            assert ack == 8193 and win == 0 and replies[-1] is None
            replies[-1] = ts
    events = ''.join('P' if k == 'probe' else 'A' for k,v in rows
                     if (k,v['port']) in [('probe',9001), ('reply',20003)])
    assert len(sent) == after['TCPWinProbe']-before['TCPWinProbe'] == 4
    assert events == ''.join('PA' if a else 'P' for a in replies)
    skipped = after['TCPACKSkippedSeq']-before['TCPACKSkippedSeq']
    assert skipped == replies.count(None)
    print('limit_ms', limit, 'probe/dupack', events, 'TCPACKSkippedSeq', skipped)
    print('probe_ms since_last_answered_probe_ms reply_us')
    last = None
    for ts, ack in zip(sent, replies):
        gap = (ts-last)/1e6 if last else None
        print(f'{(ts-start)/1e6:.3f}', '-' if gap is None else f'{gap:.3f}',
              '-' if ack is None else f'{(ack-ts)/1000:.3f}')
        # At HZ=100 the packet clock is only a proxy for kernel tick differences.
        assert gap is None or abs(gap-limit) > 10
        assert (ack is not None) == (gap is None or gap >= limit)
        if ack:
            last = ts
    print('PASS bytes=131072')


if __name__ == '__main__':
    run(int(sys.argv[1]))
