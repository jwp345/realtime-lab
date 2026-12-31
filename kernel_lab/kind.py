"""03-L. Match the sequence space of persist and keepalive on isolated loopback."""
from contextlib import contextmanager
from pathlib import Path
import socket
import struct
import sys
import time

from probes import trace, read


def counters():
    lines = Path('/proc/net/netstat').read_text().splitlines()
    assert lines[0].startswith('TcpExt:')
    values = dict(zip(lines[0].split(), lines[1].split()))
    return {k: int(values[k]) for k in ('TCPWinProbe', 'TCPKeepAlive', 'TCPACKSkippedSeq')}


@contextmanager
def capture():
    with socket.socket(socket.AF_PACKET, socket.SOCK_DGRAM, socket.htons(0x0800)) as cap:
        cap.bind(('lo', 0x0800))
        cap.setsockopt(socket.SOL_SOCKET, 35, 1)  # SO_TIMESTAMPNS on x86-64
        cap.setblocking(False)
        yield cap


def headers(cap):
    initial = {}
    while True:
        try:
            b, aux, _, _ = cap.recvmsg(96, 128)
        except BlockingIOError:
            break
        if b[9] != 6:
            continue
        h = (b[0] & 15) * 4
        s, d, seq, ack, off, flags, win = struct.unpack_from('!HHIIBBH', b, h)
        if {s, d} != {9001, 20003}:
            continue
        if flags & 2:
            initial[s] = seq
            continue
        ts = next(data for level, k, data in aux if level == socket.SOL_SOCKET and k == 35)
        sec, ns = struct.unpack('ll', ts)
        size = int.from_bytes(b[2:4], 'big') - h - (off >> 4) * 4
        yield (sec * 10**9 + ns, s, (seq-initial[s]) % 2**32, (ack-initial[d]) % 2**32,
               flags, win, size)
    drops = struct.unpack('II', cap.getsockopt(263, 6, 8))[1]  # PACKET_STATISTICS
    assert drops == 0, drops


def points(t):
    return {'emit': ('tcp_xmit_probe_skb', {
        'urgent': '%si:u32', 'mib': '%dx:u32',
        'wnd': read(t, 'tcp_sock.snd_wnd'), 'flight': read(t, 'tcp_sock.packets_out'),
        'queued': read(t, 'sock.sk_write_queue.qlen')})}


def drain(peer, total):
    received = bytearray()
    while len(received) < total:
        part = peer.recv(total-len(received))
        assert part
        received.extend(part)
    assert received == bytes(total)


def run(kind):
    persist = kind == 'persist'
    total = 20480 if persist else 8192
    with socket.socket() as listener, socket.socket() as peer:
        listener.bind(('127.0.0.1', 9001))
        listener.listen(1)
        peer.settimeout(4)
        peer.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 8192)
        peer.bind(('127.0.0.1', 20003))
        with trace(points) as (_, rows), capture() as cap:
            peer.connect(listener.getsockname())
            tx, _ = listener.accept()
            with tx:
                before = counters()
                tx.sendall(bytes(total))
                if not persist:
                    drain(peer, total)
                    tx.setsockopt(socket.IPPROTO_TCP, socket.TCP_KEEPIDLE, 1)
                    tx.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
                time.sleep(.45 if persist else 1.5)
                after = counters()
                pkts = list(headers(cap))
                if persist:
                    drain(peer, total)
    delta = {k: after[k]-v for k, v in before.items()}
    print(kind, 'sent', total, 'read_before_probe', 0 if persist else total, delta)
    print('ms_from_handshake_ack src seq ack flags rawWindow len')
    for ts, src, seq, ack, flags, win, length in pkts:
        print(f'{(ts-pkts[0][0])/1e6:.3f}', src, seq, ack, hex(flags), win, length)
    events = [v for _, v in rows if v['port'] == 9001]
    print('tcp_xmit_probe_skb', events)
    assert len(events) == 1
    ev = events[0]
    assert ev['urgent'] == ev['flight'] == 0
    assert (ev['wnd'] == 0) == (ev['queued'] > 0) == persist
    assert (delta['TCPWinProbe'], delta['TCPKeepAlive']) == ((1, 0) if persist else (0, 1))
    at, = [i for i,p in enumerate(pkts) if p[1] == 9001 and not p[-1]]
    assert pkts[at][2:5] == (8192, 1, 16)
    for p in (pkts[at-1], pkts[at+1]):
        assert p[1] == 20003 and p[3] == 8193 and (p[5] == 0) == persist
    print('PASS bytes', total)


if __name__ == '__main__':
    run(sys.argv[1])
