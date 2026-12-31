"""03-Z. Bound the ready-list insertion in a loopback callback."""
import csv
import gzip
import io
import os
from pathlib import Path
import re
import statistics
import subprocess as sp
import sys
import tempfile

from worker import Worker
from latency import run, anchor
from polljoin import join
from btf import Types


class Callback(Worker):
    def setup(self,name):
        t = Types()
        base = t.offset('eppoll_entry.base')-t.offset('eppoll_entry.wait')
        self.link = t.offset('epitem.rdllink')
        item = f'{base:+d}(%di)'
        ep = f"+{t.offset('epitem.ep')}({item})"
        args = (f'item={item}:x64 link=+{self.link}({item}):x64 '
                f"overflow=+{t.offset('eventpoll.ovflist')}({ep}):x64 "
                f"mask=+{t.offset('epitem.event.events')}({item}):x32 "
                f"fd=+{t.offset('epitem.ffd.fd')}({item}):u32 key=%cx:x32")
        self.probe('p','cbstart','ep_poll_callback '+args,'kprobe_events')
        self.probe('r','cbend','ep_poll_callback','kprobe_events')

    def save(self,path):
        stack = []
        with path.open('w') as f:
            for t,k,v in self.rows:
                if k=='cbstart':
                    x = {key:int(val,0) for key,val in re.findall(r'(\w+)=(0x[0-9a-f]+|\d+)',v)}
                    ok = (x['item']!=0 and x['item']+self.link==x['link'] and
                          x['overflow']==2**64-1 and x['mask']&x['key']&1)
                    stack.append((t,x['fd'],int(ok)))
                elif k=='cbend':
                    a,fd,ok = stack.pop()
                    print(a,t,fd,ok,file=f)
        assert not stack


def trial(path):
    sp.run(['ip','link','set','lo','up'],check=True)
    label,p,c = path.name.split('-')
    if label=='long':
        os.environ['GODEBUG']='traceadvanceperiod=2140000000'
    os.environ.update(GOMAXPROCS=p,LAB_COMPETE=c,LAB_TRACE=str(path/'go.trace'),LAB_POLL='1')
    with tempfile.TemporaryDirectory() as tmp, Callback() as w:
        d = Path(tmp)
        a = anchor()
        run(d,'idle',path.name,path/'data',observer=w.observe)
        b = anchor()
        assert abs(a-b)<50000
        w.save(path/'callback')
        (path/'poll').write_bytes((d/'poll').read_bytes())
        (path/'offset').write_text(str((a+b)//2))
        (path/'origin').write_text((d/'client').read_text().splitlines()[300].split()[0])


def analyze(path,out):
    from bisect import bisect_left
    buf = io.StringIO()
    join(path,buf)
    buf.seek(0)
    origin = int((path/'origin').read_text())
    calls = sorted(tuple(map(int,l.split())) for l in (path/'callback').read_text().splitlines())
    groups = [[],[]]
    peak = (0,0,0)
    fds = set()
    for row,raw in zip(csv.reader(buf),csv.reader((path/'data').open())):
        i,rx = int(row[1]),int(row[3])
        resp = origin+sum(map(int,raw[4:5]+raw[6:9]))
        peak = max(peak,(rx,i,resp))
        hits = calls[bisect_left(calls,(resp-1000,)):bisect_left(calls,(resp+rx+1000,))]
        extra = ['']*4
        if len(hits)==1 and hits[0][3] and row[10]:
            a,b,fd,_ = hits[0]
            fds.add(fd)
            enter = int(row[10])
            leave = int(row[12])+int(row[13])
            lo,hi = a-resp,b-resp
            extra = [lo,hi,enter-hi,leave-hi]
            groups[int(i%20==0)].append([i,rx,lo,hi,hi-lo,enter,leave,enter-hi,leave-hi])
        print(*row,*extra,sep=',',file=out)
    assert len(fds)==1
    rx,i,resp = peak
    offset = int((path/'offset').read_text())
    print(path.name,'peak_rx',i,rx,'events relative to response ns')
    with (path/'events').open() as stream:
        for line in stream:
            m = re.search(r'Time=(\d+)',line)
            if not m:
                continue
            rel = int(m[1])+offset-resp
            if not -100000<=rel<=rx:
                continue
            if ' Sync ' in line:
                print('trace sync',rel)
            if 'Running->Waiting' in line and 'Reason="sync"' in line:
                stack = [next(stream,'') for _ in range(5)]
                if any('runtime.traceAdvance ' in s for s in stack):
                    print('runtime.traceAdvance blocked',rel)
    for j,g in enumerate(groups):
        print(path.name,'target',j,'callback_matches',len(g),'enter_after_end_gt1us',
              sum(r[7]>1000 for r in g),'enter_before_start_gt1us',sum(r[5]<r[2]-1000 for r in g),
              'return_before_end_gt1us',sum(r[8]<-1000 for r in g))
        print('median ns [rx start end width enter leave enter-end leave-end]',
              [statistics.median(x) for x in list(zip(*g))[1:]])
        print('min/max enter-end',min(r[7] for r in g),max(r[7] for r in g))
        print('max_rx id and ns',max(g,key=lambda r:r[1]))


if __name__=='__main__':
    root = Path(sys.argv[1])
    if len(sys.argv)==2:
        for key in ['idle-1-0','idle-1-1','idle-2-1','long-1-0','long-1-1']:
            path = root/key
            path.mkdir()
            sp.run(['unshare','-n',sys.executable,'-B',__file__,str(path),'trial'],check=True)
    elif sys.argv[2]=='trial':
        trial(root)
    else:
        with gzip.open(sys.argv[2],'wt') as out:
            print('case,id,rtt,rx,spin_overlap,waits,park_rel,ready_rel,runnable,tail,enter_rel,waitms,before,inside,after,spin_end_to_enter,cb_start,cb_end,enter_minus_end,leave_minus_end',file=out)
            for path in sorted(root.iterdir()):
                analyze(path,out)
