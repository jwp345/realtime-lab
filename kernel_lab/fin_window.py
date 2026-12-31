"""03-R. Compare last data ACK and FIN ACK without closing the reader."""
import socket
import sys
import time

from kind import capture, headers, drain
from probes import trace
from window import windows


def points(t):
    events = windows(t)
    events['fin'] = ('tcp_fin', events['selectwin'][1])
    return events


def run(size):
    with socket.socket() as server, socket.socket() as peer:
        server.bind(('127.0.0.1',9001))
        server.listen()
        peer.settimeout(5)
        peer.setsockopt(socket.SOL_SOCKET,socket.SO_RCVBUF,size)
        peer.bind(('127.0.0.1',20003))
        with trace(points) as (_, rows), capture() as cap:
            peer.connect(server.getsockname())
            with server.accept()[0] as tx:
                tx.sendall(bytes(size))
                time.sleep(.12)
                drain(peer,size)
                time.sleep(.1)
                tx.shutdown(socket.SHUT_WR)
                time.sleep(.15)
                packets = list(headers(cap))
                assert peer.recv(1) == b''
    print('request',size,'src seq ack flags raw_win len')
    for _,s,q,a,f,w,n in packets:
        print(s,q,a,hex(f),w,n)
    print('stage r backlog mss old_win advanced remaining free candidate expected')
    expected = None
    for k,v in rows:
        if v['port'] != 20003:
            continue
        if k=='header':
            win = socket.ntohs(v['raw'])
            if expected is not None:
                assert win == expected == v['selected']
            print('header',win)
            continue
        advanced = (v['nxt']-v['wup']) % 2**32
        old, mss = v['wnd'], v['mss']
        remain = max(old-advanced,0)
        free = min(v['sst'],(v['rb']-v['r']-v['backlog']+1)//2)
        cand = free//mss*mss if old>free or old<=free-mss else old
        expected = max(remain,cand)
        if k == 'fin':
            assert (old,advanced,v['r'],cand,expected)==(size,1,1280,size//2,size-1)
        print(k,v['r'],v['backlog'],mss,old,advanced,remain,free,cand,max(remain,cand))
    assert sum(k=='fin' and v['port']==20003 for k,v in rows)==1
    assert [(a,w) for _,s,q,a,f,w,n in packets if s==20003][-2:] == [(size+1,size),(size+2,size-1)]
    assert any(s==9001 and q==size+1 and f&1 and n==0 for _,s,q,a,f,w,n in packets)
    print('PASS received',size,'EOF')


if __name__=='__main__':
    run(int(sys.argv[1]))
