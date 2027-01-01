"""03-AG. Compare host scheduling occupancy using local, unpublished ETW slices."""
import csv
import gzip
from collections import defaultdict
from pathlib import Path
from etwjoin import analyze, stages

old = 'apart103 same104 same105 apart106 same107 same108'.split()
new = 'quiet301 same302 apart303 quiet304 apart305 same306 quiet307 same308'.split()


def occupancy(rows, start, end, src=None):
    by_cpu = defaultdict(int)
    kinds = [0]*3
    source = [0]*3
    delta = defaultdict(int, {start:0, end:0})
    for a,b,c,k in rows:
        a,b = max(a,start),min(b,end)
        if b<=a:
            continue
        by_cpu[c] += b-a
        kinds[k] += b-a
        if c==src:
            source[k] += b-a
        if k==0:
            delta[a] += 1
            delta[b] -= 1
    span = end-start
    assert set(by_cpu)==set(range(12)) and set(by_cpu.values())=={span}
    prev, idle, full = start,0,0
    for t in sorted(delta):
        if idle==0:
            full += t-prev
        idle += delta[t]
        prev = t
    return [span,*kinds,full,*source]


with gzip.open('results/03-AG-go.csv.gz','wt') as guest, gzip.open('results/03-AG-host.csv.gz','wt') as host:
    print('case,id,resp_ns,rx,ep_exit,gap,'+','.join(stages)+',read_enter,off_min,off_max',file=guest)
    print('case,out_ns,in_ns,cpu_out,cpu_in,old_state,reason_raw',file=host)
    for case in new:
        analyze(case,guest,host)

with open('results/03-AG-load.csv','w',newline='') as out:
    writer = csv.writer(out,lineterminator='\n')
    writer.writerow('case,window,span_ns,idle_ns,wsl_ns,other_ns,all_busy_ns,src_idle_ns,src_wsl_ns,src_other_ns'.split(','))
    for case in old+new:
        root = Path('bin')/case
        resp = list(map(int,root.with_suffix('.data.resp').read_text().split()))
        sync = [list(map(int,s.split(','))) for s in root.with_suffix('.sync').read_text().splitlines()]
        offset = (min(x for x,y in sync)+max(y for x,y in sync))//2
        with root.with_suffix('.load').open() as f:
            rows = [tuple(map(int,line.split())) for line in f]
        writer.writerow([case,'run',*occupancy(rows,resp[0]+offset,resp[-1]+offset)])
        if case in ('same105','same107'):
            with gzip.open('results/03-AF-go.csv.gz','rt') as f:
                peak = max((r for r in csv.DictReader(f) if r['case']==case),key=lambda r:int(r['gap']))
            t = int(peak['resp_ns'])+int(peak['ep_exit'])
            assert resp[int(peak['id'])-1]-resp[0]==int(peak['resp_ns'])
            with gzip.open('results/03-AF-host.csv.gz','rt') as f:
                switches = [r for r in csv.DictReader(f) if r['case']==case and r['old_state']=='1'
                      and int(r['out_ns'])<t+int(peak['gap']) and int(r['in_ns'])>t]
            for p in switches:
                a,b = (resp[0]+int(p[k]) for k in ('out_ns','in_ns'))
                print(case,'peak request',peak['id'],'Ready',p)
                writer.writerow([case,'ready_'+p['out_ns'],*occupancy(rows,a,b,int(p['cpu_out']))])
