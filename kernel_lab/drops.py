"""03-Q. Distinguish socket drops from ACK suppression on the 03-B path."""
import re
import subprocess
import sys
import time
from pathlib import Path

from kind import counters, capture, headers, drain
from probes import read, trace
from rto import pressure


def points(t):
    fields = {'drops': read(t, 'sock.sk_drops.counter')}
    return {'inbound': ('tcp_rcv_established', fields), 'reply': ('tcp_send_dupack', fields)}


def run(limit):
    path = Path('/proc/sys/net/ipv4/tcp_invalid_ratelimit')
    with pressure() as peer:
        with trace(points) as (_, rows), capture() as cap:  # trace rejects host netns
            orig = path.read_text()
            try:
                path.write_text(str(limit))
                assert int(path.read_text()) == limit
                prev = counters()
                peer.connect(('127.0.0.1',9001))
                base = time.monotonic()
                print('limit_ms',limit,'at_ms Recv-Q d probes replies skipped')
                for n,at in enumerate((.19,.51,1.10,2.0)):
                    time.sleep(max(0,base+at-time.monotonic()))
                    out = subprocess.check_output(['ss','-Hntm','sport = :20003'],text=True)
                    d = int(re.search(r',d(\d+)\)',out)[1])
                    c = counters()
                    p = c['TCPWinProbe']-prev['TCPWinProbe']
                    skip = c['TCPACKSkippedSeq']-prev['TCPACKSkippedSeq']
                    print(round((time.monotonic()-base)*1000),out.split()[1],d,p,p-skip,skip)
                    assert int(out.split()[1]) == 8192 and d == p == n
                packets = list(headers(cap))
            finally:
                path.write_text(orig)
        drain(peer,131072)
    rx = [(k,v['drops']) for k,v in rows if v['port']==20003]
    zero = next(t for t,s,_,a,_,w,_ in packets if s==20003 and a==8193 and not w)
    tail = [(round((t-zero)/1e6,3),s,seq,ack,size) for t,s,seq,ack,_,_,size in packets if t>zero]
    print('ms_from_zero src seq ack len',tail)
    print('receiver entry sk_drops',rx)
    assert [k for k,d in rx].count('reply') == 3-skip
    assert [d for k,d in rx if k=='inbound'][-3:] == [0,1,2]
    assert sum(s==9001 and seq==8192 and not size for _,s,seq,_,size in tail)==3
    assert sum(s==20003 and ack==8193 for _,s,_,ack,_ in tail)==3-skip
    assert skip == int(limit==500)
    print('PASS bytes=131072')


if __name__ == '__main__':
    run(int(sys.argv[1]))
