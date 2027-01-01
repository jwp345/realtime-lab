"""03-AF. Use alternating CPU markers to select the host VP thread, then bound descheduling."""
from bisect import bisect_right
from collections import defaultdict
import csv
import gzip
from pathlib import Path
import sys
from dispatch import stages


def overlap(a,b,start,end):
    return max(0,min(b,end)-max(a,start))


def analyze(case,guest,host):
    def file(ext):
        return Path('bin')/(case+'.'+ext)
    def lines(ext):
        return [list(map(int,l.split())) for l in file(ext).read_text().splitlines()]
    def csvrows(ext):
        with file(ext).open() as f:
            return list(csv.reader(f))
    clock = [list(map(int,r)) for r in csvrows('sync')]
    low = min(x[0] for x in clock)-1000
    high = max(x[1] for x in clock)+1000
    print(case,file('counts').read_text(),'sync_ns',clock,'padded',low,high)
    markers = lines('cal')
    assert [c for c,a,b in markers]==[10,11]*3
    runs,active = defaultdict(list),{}
    events,states = lines('cs'),lines('states')
    assert len(events)==len(states)
    for (t,prev,nxt),(cpu,state,reason) in sorted(zip(events,states),key=lambda x:x[0][0]):
        if prev and prev in active:
            a,oldcpu = active.pop(prev)
            assert oldcpu==cpu and a<=t
            runs[prev].append((a,t,cpu,state,reason))
        if nxt:
            assert nxt not in active
            active[nxt]=(t,cpu)
    def score(v):
        # Omit 5ms at each end, much more than the observed alignment uncertainty.
        return [sum(overlap(a,b,start+5000000,end-5000000) for a,b,*_ in v)/(end-start-10000000)
                for c,start,end in markers]
    scores = {key:score(v) for key,v in runs.items()}
    ids = [k for k,s in scores.items() if min(s[::2])>.85 and max(s[1::2])<.15]
    tid, = ids
    print('unique CPU10 match percentages', [round(x*100,2) for x in scores[tid]])
    intervals = runs[tid]
    pauses = [(x[1],y[0],x[2],y[2],x[3],x[4]) for x,y in zip(intervals,intervals[1:])]
    resp = [r[0] for r in lines('data.resp')]
    origin = resp[0]
    assert intervals[0][0]<resp[0]+low and intervals[-1][1]>resp[-1]+high
    for a,b,c,d,state,reason in pauses:
        if b>=origin-1000000 and a<resp[-1]+10000000:
            print(case,a-origin,b-origin,c,d,state,reason,sep=',',file=host)
    raw = csvrows('data')
    endtimes = [p[1] for p in pauses]
    results = []
    for row in csvrows('data.phases'):
        i,rx,gap,ep,*parts = map(int,row[1:])
        assert sum(parts)==gap and ep+gap==int(raw[i-1][5])
        t = resp[i-1]+ep
        candidate = []
        for p in range(bisect_right(endtimes,t+low),len(pauses)):
            a,b,c,d,state,reason = pauses[p]
            if a>=t+gap+high:
                break
            candidate.append((a-t,b-t,c,d,state,reason))
        # Intersection across all shifts is a conservative lower bound.
        floor = sum(overlap(a,b,high,gap+low) for a,b,*_ in candidate)
        ceiling = min(gap,sum(overlap(a,b,low,gap+high) for a,b,*_ in candidate))
        assert 0<=floor<=ceiling<=gap
        print(case,i,resp[i-1]-origin,rx,ep,gap,*parts,floor,ceiling,sep=',',file=guest)
        results.append((gap,i,ep,parts,floor,ceiling,candidate))
    print('requests',len(resp),'matched',len(results),'lower bound >100us',sum(r[4]>100000 for r in results))
    for r in sorted(results,reverse=True)[:2]:
        print('peak [gap,id,ep_exit,segments,lower,upper,host switch intervals]',r)
    print(file('log').read_text().strip())


if __name__=='__main__':
    tag = '03-AH' if sys.argv[1:2]==['--ah'] else '03-AF'
    with gzip.open(f'results/{tag}-go.csv.gz','wt') as guest, gzip.open(f'results/{tag}-host.csv.gz','wt') as host:
        print('case,id,resp_ns,rx,ep_exit,gap,'+','.join(stages)+',read_enter,off_min,off_max',file=guest)
        print('case,out_ns,in_ns,cpu_out,cpu_in,old_state,reason_raw',file=host)
        for case in sys.argv[2 if tag=='03-AH' else 1:]:
            analyze(case,guest,host)
