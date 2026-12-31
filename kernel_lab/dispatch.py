"""03-AC. Trace the original Go executable without changing return addresses."""
from contextlib import contextmanager
from bisect import bisect_left
import csv
import gzip
import os
from pathlib import Path
import re
import statistics
import subprocess as sp
import sys
import tempfile
from probes import ROOT
from cpuplace import trial

stages = ['epback','ready','pollback','getp','acquire','execute','waitback','retry']


def locations(exe):
    symbols = {s[2]:int(s[0],16) for l in sp.check_output(['nm',exe],text=True).splitlines()
               if len(s:=l.split())==3 and s[1]=='T'}
    def after(fn,callee):
        lines = sp.check_output(['objdump','-d','--disassemble='+fn,exe],text=True).splitlines()
        return [int(lines[i+1].split(':')[0],16) for i,l in enumerate(lines)
                if 'call' in l and '<'+callee+'>' in l]
    v = {'epback':after('runtime.netpoll','internal/runtime/syscall/linux.EpollWait'),
         'ready':[symbols['runtime.netpollready']],
         'pollback':after('runtime.findRunnable','runtime.netpoll'),
         'getp':[symbols['runtime.pidleget']], 'acquire':[symbols['runtime.acquirep']],
         'execute':[symbols['runtime.execute']],
         'waitback':after('internal/poll.(*FD).Read','internal/poll.(*pollDesc).wait'),
         'retry':[symbols['syscall.read']]}
    loads = sp.check_output(['readelf','-lW',exe],text=True).splitlines()
    for key,addrs in v.items():
        assert len(addrs)==(2 if key=='pollback' else 1)
        for j,addr in enumerate(addrs):
            off, = [addr-int(s[2],16)+int(s[1],16) for s in map(str.split,loads)
                    if s and s[0]=='LOAD' and int(s[2],16)<=addr<int(s[2],16)+int(s[4],16)]
            yield key+str(j),off


@contextmanager
def instrument(inst,exe,extra=()):
    group = 'gostage'+str(os.getpid())
    names = []
    def register(line):
        with os.fdopen(os.open(ROOT/'uprobe_events',os.O_WRONLY|os.O_APPEND),'w') as f:
            f.write(line+'\n')
    try:
        for name,off in [*locations(exe),*extra]:
            register(f'p:{group}/{name} {exe}:0x{off:x}')
            names.append(name)
            (inst/'events'/group/name/'enable').write_text('1')
        yield
    finally:
        for key in reversed(names):
            (inst/'events'/group/key/'enable').write_text('0')
            register('-:'+group+'/'+key)


def report(d,case,rows,dest):
    from slowpath import explain
    explain(d,case,rows)
    origin = int((d/'client').read_text().splitlines()[300].split()[0])
    data = list(csv.reader((d/'data').open()))
    points = []
    for t,p,s in rows:
        key = s.split(':',1)[0][:-1]
        if key in stages:
            points.append((t,p,key))
    points.sort(key=lambda x:x[0])
    times = [p[0] for p in points]
    good = []
    with open(str(dest)+'.phases','w') as f:
        for raw,r in zip(data,csv.reader(open(dest))):
            i,rx = int(r[1]),int(r[3])
            assert int(raw[3])==i
            resp = origin+sum(map(int,raw[4:5]+raw[6:9]))
            if r[11]!='1':
                continue
            a,b = int(r[10]),int(r[5])
            events = points[bisect_left(times,resp+a):bisect_left(times,resp+b+1)]
            if b-a>=150000:
                print('long',case,i,'rx',rx,'gap',b-a,'steps',[(t-resp,k) for t,p,k in events][:30])
            if [k for t,p,k in events]!=stages or len(set(p for t,p,k in events))!=1:
                continue
            marks = [a]+[t-resp for t,p,k in events]+[b]
            pieces = [y-x for x,y in zip(marks,marks[1:])]
            assert sum(pieces)==b-a and min(pieces)>=0
            row = [i,rx,b-a,a,*pieces]
            print(case,*row,sep=',',file=f)
            good.append(row)
    print('linked',case,len(good),len(data))
    assert good
    print('median [rx gap exit and segments]',[statistics.median(x) for x in list(zip(*good))[1:]])
    print('maxgap',case,max(good,key=lambda r:r[2]))


if __name__=='__main__':
    if len(sys.argv)==3:
        trial(sys.argv[1],sys.argv[2],instrument,report)
    else:
        with tempfile.TemporaryDirectory() as tmp:
            with gzip.open(sys.argv[1],'wt') as out:
                print('case,id,rx,gap,ep_exit,'+','.join(stages)+',read_enter',file=out)
                for n in range(1,7):
                    dest = Path(tmp)/str(n)
                    case = ('same' if n%3 else 'apart')+str(n)
                    sp.run(['unshare','-n',sys.executable,'-B',__file__,case,str(dest)],check=True)
                    out.write(Path(str(dest)+'.phases').read_text())
                    out.flush()
