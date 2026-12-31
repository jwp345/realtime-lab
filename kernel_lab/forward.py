"""03-O. Account for the forced send from the 03-G control."""
import re
import socket
import subprocess
import sys
import time

from kind import drain
from probes import read, trace
from run import show


def points(t):
    fields = dict(f=read(t, 'sock.sk_forward_alloc'), w=read(t, 'sock.sk_wmem_queued'))
    return {
        'send': ('tcp_sendmsg_locked', dict(fields, request='%dx:u64')),
        'schedule': ('__sk_mem_schedule', dict(fields, deficit='%si:u32', kind='%dx:u32')),
        'empty': ('tcp_skb_entail', dict(fields, base=read(t, 'sk_buff.truesize', '%si'))),
        'push': ('tcp_push', fields),
        'reclaim': ('__sk_mem_reclaim', dict(fields, amount='%si:u32')),
    }


def snap():
    raw = subprocess.check_output(['ss', '-Hntm', 'sport = :9001'], text=True)
    values = dict(re.findall(r'([a-z]+)(\d+)', re.search(r'skmem:\((.*?)\)', raw)[1]))
    return (int(raw.split()[2]), *(int(values[k]) for k in ('tb','f','w')))


def run(n):
    with socket.socket() as listener, socket.socket() as peer:
        listener.setsockopt(socket.SOL_SOCKET, socket.SO_SNDBUF, 8192)
        listener.bind(('127.0.0.1', 9001))
        listener.listen(1)
        peer.settimeout(5)
        peer.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 8192)
        peer.bind(('127.0.0.1', 20003))
        peer.connect(listener.getsockname())
        with listener.accept()[0] as tx:
            tx.setblocking(False)
            total = 0
            while total < 131072:
                try:
                    total += tx.send(bytes(131072-total))
                except BlockingIOError:
                    break
            time.sleep(.30)
            before = snap()
            assert total == 20480 and before == (12288,16384,256,16128), before
            with trace(points) as (_, rows):
                assert tx.send(bytes(n)) == n
            after = snap()
            drain(peer, total+n)
    print('retry', n, 'before Send-Q tb f w', *before)
    events = [(k,v) for k,v in rows if v['port'] == 9001]
    for k,v in events:
        show(k,v)
    deficits = [1024] + ([n-3072] if n > 3072 else [])
    assert [v['deficit'] for k,v in events if k == 'schedule'] == deficits
    assert [v['base'] for k,v in events if k == 'empty'] == [1280]
    assert not any(k == 'reclaim' for k,v in events)
    allocated = sum(((d+4095)//4096)*4096 for d in deficits)
    expected = (12288+n, 16384, 256+allocated-1280-n, 16128+1280+n)
    assert after == expected, after
    assert any(k == 'push' and (v['f'],v['w']) == after[2:] for k,v in events)
    print('after Send-Q tb f w', *after, 'delta(f+w)', allocated)
    print('PASS bytes', total+n)


if __name__ == '__main__':
    run(int(sys.argv[1]))
