"""03-S. Match ACK packets, receiver timer and per-ACK RTT samples."""
import gzip
import socket
import struct
import sys
import time

from kind import capture, drain
from probes import trace, read


def points(t):
    ack = {k:read(t,'inet_connection_sock.icsk_ack.'+k,fmt=fmt)
           for k,fmt in [('quick','u8'),('ato','u32'),('rcv_mss','u16')]}
    return {'now':('tcp_send_ack',ack), 'delay':('tcp_send_delayed_ack',ack),
            'cleanup':('tcp_cleanup_rbuf',dict(ack,r=read(t,'sock.sk_backlog.rmem_alloc.counter'))),
            'timer':('tcp_delack_timer_handler',dict(ack,pending=read(t,'inet_connection_sock.icsk_ack.pending',fmt='u8'))),
            'rtt':('tcp_ack_update_rtt', {'sample':'%dx:u64','prev8':read(t,'tcp_sock.srtt_us')})}


def run(mode):
    with gzip.open('/proc/config.gz','rt') as f:
        assert 'CONFIG_HZ=100\n' in f.readlines()
    with socket.socket() as server, socket.socket() as peer:
        server.bind(('127.0.0.1',9001))
        server.listen()
        peer.settimeout(5)
        peer.setsockopt(socket.SOL_SOCKET,socket.SO_RCVBUF,8192)
        peer.bind(('127.0.0.1',20003))
        peer.connect(server.getsockname())
        with server.accept()[0] as tx, trace(points) as (_, rows), capture() as cap:
            # Start capture after handshake, so decode absolute sequence numbers here.
            tx.sendall(bytes(8192))
            if mode=='quick':
                peer.setsockopt(socket.IPPROTO_TCP,socket.TCP_QUICKACK,1)
            if mode=='read':
                drain(peer,8192)
            time.sleep(.16)
            info = tx.getsockopt(socket.IPPROTO_TCP,socket.TCP_INFO,104)
            rto = struct.unpack_from('I',info,8)[0]
            srtt = struct.unpack_from('I',info,68)[0]
            stamps = []
            while True:
                try:
                    b,aux,_,_ = cap.recvmsg(96,128)
                except BlockingIOError:
                    break
                if b[9]!=6:
                    continue
                s,d,seq,ack = struct.unpack_from('!HHII',b,(b[0]&15)*4)
                if {s,d} != {9001,20003}:
                    continue
                sec,ns = struct.unpack('ll',next(x for l,k,x in aux if l==socket.SOL_SOCKET and k==35))
                stamps.append((s,seq if s==9001 else ack,sec*10**9+ns))
            assert [s for s,_,_ in stamps]==[9001,20003]*2
            gaps = []
            for i in (0,2):
                assert (stamps[i+1][1]-stamps[i][1])%2**32 == 4096
                gaps.append((stamps[i+1][2]-stamps[i][2])/1000)
            if mode!='read':
                drain(peer,8192)
    print(mode,'data_to_ack_us',gaps)
    values = []
    for k,v in rows:
        if v['port']==20003 and k!='rtt':
            print(k,'quick',v['quick'],'ato_ticks',v['ato'],'mss',v['rcv_mss'])
            if k=='cleanup':
                print('rmem',v['r'])
            if k=='timer':
                print('pending',v['pending'])
        if v['port']==9001 and k=='rtt':
            prev = v['prev8']
            if values:
                assert prev==values[-1]
            after = prev+v['sample']-(prev>>3)
            values.append(after)
            print('srtt8_before',prev,'sample_us',v['sample'],'srtt8_after',after)
    print('TCP_INFO srtt_us',srtt,'rto_us',rto)
    assert len(values)==2 and values[-1]>>3 == srtt
    assert any(k=='delay' and v['port']==20003 for k,v in rows)
    seq = [k for k,v in rows if v['port']==20003 and k!='rtt']
    second = seq.index('now',seq.index('delay')+1)
    assert ('timer' in seq[:second]) == (mode!='read')
    print('PASS bytes=8192')


if __name__=='__main__':
    run(sys.argv[1])
