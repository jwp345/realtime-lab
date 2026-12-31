"""Compare window selection inputs with the actual outgoing TCP header."""
import socket
import sys
from pathlib import Path
from probes import read
from run import sample, show


def windows(t):
    data = '+{}(%si)'.format(t.offset('sk_buff.data'))
    inputs = {
        'r': read(t, 'sock.sk_backlog.rmem_alloc.counter'),
        'rb': read(t, 'sock.sk_rcvbuf'),
        'backlog': read(t, 'sock.sk_backlog.len'),
        'mss': read(t, 'inet_connection_sock.icsk_ack.rcv_mss', fmt='u16'),
        'clamp': read(t, 'tcp_sock.window_clamp'),
        'sst': read(t, 'tcp_sock.rcv_ssthresh'),
        'wnd': read(t, 'tcp_sock.rcv_wnd'),
        'wup': read(t, 'tcp_sock.rcv_wup'),
        'nxt': read(t, 'tcp_sock.rcv_nxt'),
    }
    return {
        'selectwin': ('__tcp_select_window', inputs),
        'header': ('tcp_v4_send_check', {
            'raw': read(t, 'tcphdr.window', data, 'u16'),
            'selected': read(t, 'tcp_sock.rcv_wnd'),
        }),
    }


def explain(rcv):
    assert Path('/proc/sys/net/ipv4/tcp_adv_win_scale').read_text().strip() == '1'
    rows, _ = sample(windows, rcv)
    zero = False
    predicted = None
    for label, v in rows:
        if v['port'] != 20003:
            continue
        if label == 'header':
            win = socket.ntohs(v.pop('raw'))
            show(label, dict(v, advertised=win))
            assert win == v['selected']
            if predicted is not None:
                assert win == predicted, (win, predicted)
                predicted = None
            zero |= win == 0
            continue
        received = (v.pop('nxt') - v.pop('wup')) % (1 << 32)
        unused = max(0, v['wnd'] - received)
        space = v['rb'] - v['r'] - v['backlog']
        free = space - (space >> 1)
        allowed = v['rb'] >> 1
        full = min(allowed, v['clamp'])
        mss = min(v['mss'], full)
        early = free < (full >> 1) and (free < (allowed >> 4) or free < mss)
        capped = min(free, v['sst'])
        candidate = v['wnd']
        if early:
            candidate = 0
        elif candidate <= capped - mss or candidate > capped:
            candidate = capped // mss * mss
        elif mss == full and capped > candidate + full // 2:
            candidate = capped
        predicted = max(unused, candidate)
        show(label, dict(v, unused=unused, space=space, free=free,
                         full=full, early_zero=int(early), candidate=candidate, predicted=predicted))
    assert zero and predicted is None and any(k == 'selectwin' for k, _ in rows)
    print('PASS: calculated and observed windows agree, including zero')


if __name__ == '__main__':
    explain(int(sys.argv[1]))
