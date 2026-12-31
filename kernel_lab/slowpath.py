"""Retain only relative times and categories around the slowest echoes."""
import csv
import re


def explain(d,case,rows):
    pings = [int(l.split()[0]) for l in (d/'client').read_text().splitlines()]
    data = list(csv.reader((d/'data').open()))
    slow = sorted(data,key=lambda r:-int(r[9]))
    names = {}
    def label(pid):
        return names.setdefault(int(pid),'T'+str(len(names)+1))
    def who(name):
        if name.startswith('rtping'):
            return 'client'
        return 'peer' if name=='rtpeer' else 'other'
    for j,r in enumerate(slow):
        if j>0 and int(r[9])<800000:
            break
        i = int(r[3])
        start = pings[i+299]
        resp = start+sum(map(int,r[6:9]))
        end = resp+int(r[9])
        print('timeline',case,i,'rx_ns',end-resp,'start_ns',start-resp)
        for t,p,s in sorted(rows,key=lambda row:row[0]):
            if t<start-1000 or t>end+1000:
                continue
            delta = t-resp
            m = re.match(r'sys_enter: NR (\d+) \(([^)]+)',s)
            if m:
                args = m[2].split(', ')
                call = {'0':'read','1':'write','281':'epoll_pwait'}[m[1]]
                print(delta,label(p),call,'timeout_ms' if m[1]=='281' else 'bytes',
                      int(args[3 if m[1]=='281' else 2],16))
            m = re.match(r'sys_exit: NR (\d+) = (-?\d+)',s)
            if m:
                print(delta,label(p),'exit',m[1],int(m[2]))
            m = re.search(r'sched_wakeup: comm=rtping\d+ pid=(\d+)',s)
            if m:
                print(delta,label(m[1]),'wake')
            m = re.search(r'prev_comm=(.*?) prev_pid=(\d+).*prev_state=(\S+).*next_comm=(.*?) next_pid=(\d+)',s)
            if m:
                if who(m[1])=='client':
                    print(delta,label(m[2]),'out',m[3],'to',who(m[4]))
                if who(m[4])=='client':
                    print(delta,label(m[5]),'in from',who(m[1]))
