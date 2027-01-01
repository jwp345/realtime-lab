"""Package or verify 03-AI. No tracefs or private files needed for verification."""
from collections import defaultdict
import csv
import gzip
from pathlib import Path
from statistics import median
import sys

root = Path(__file__).resolve().parents[1]
summary = root/'results/03-AI.csv'
samples = root/'results/03-AI-rows.csv.gz'
levels = 'bare timeline packet kernel probe deep split'.split()
orders = ['0361524','4251630','2514036','6304152']
fields = 'block,level,n,p50_ns,p99_ns,max_ns,matched'
plan = [(str(b),levels[int(i)]) for b,order in enumerate(orders,1) for i in order]


def pack():
    with summary.open('w') as s, gzip.open(samples,'wt') as raw:
        print(fields,file=s)
        print('block,level,id,rtt_ns,gap_ns',file=raw)
        for block,level in plan:
            base = root/'bin/ai'/(block+'-'+level)
            s.write(base.with_suffix('.summary').read_text())
            if level!='bare':
                with base.with_suffix('.rows').open() as f:
                    for i,line in enumerate(f,1):
                        print(block,level,i,line.strip(),sep=',',file=raw)


def quant(xs,p):
    return sorted(xs)[(len(xs)*p-1)//100]


def us(ns):
    return f'{ns/1000:.3f}'


if '--pack' in sys.argv:
    pack()
rtt,gaps = defaultdict(list),defaultdict(list)
with gzip.open(samples,'rt') as f:
    reader = csv.reader(f)
    assert next(reader)==['block','level','id','rtt_ns','gap_ns']
    for block,level,i,r,g in reader:
        key = block,level
        assert key in plan and level!='bare' and len(rtt[key])+1==int(i)
        rtt[key].append(int(r))
        if g:
            assert 0<=int(g)<=int(r)+2000
            gaps[key].append(int(g))
        if int(r)>=1000000:
            print('RTT>=1ms block level id rtt_ns gap_ns',block,level,i,r,g or 'NA')
with summary.open() as f:
    assert next(f).strip()==fields
    rows = list(csv.reader(f))
assert [(b,l) for b,l,*_ in rows]==plan
stats = {}
for b,l,*values in rows:
    n,m,p,x,k = map(int,values)
    key = b,l
    assert 0<m<=p<=x and n>0
    if l!='bare':
        assert len(rtt[key])==n
        assert [quant(rtt[key],q) for q in (50,99,100)]==[m,p,x]
    assert len(gaps[key])==k and ((k>0)==(levels.index(l)>=3))
    stats[key] = [n,m,p,x,k]+([quant(gaps[key],q) for q in (50,99,100)] if k else [])

print('RTT: level requests median_of_p50_us median_of_p99_us max_us runs_max_ge_1ms')
for l in levels:
    ns,m,p,x = list(zip(*(stats[b,l] for b in '1234')))[:4]
    print(l,sum(ns),us(median(m)),us(median(p)),us(max(x)),sum(v>=1000000 for v in x))
print('Gap: level matched median_of_p50_us median_of_p99_us max_us ge134us ge1ms')
for l in levels[3:]:
    k,m,p,x = list(zip(*(stats[b,l][4:] for b in '1234')))
    allg = [v for b in '1234' for v in gaps[b,l]]
    print(l,sum(k),us(median(m)),us(median(p)),us(max(x)),sum(v>=134000 for v in allg),sum(v>=1000000 for v in allg))
for metric,index,start in [('RTT50',1,0),('RTT99',2,0),('gap50',5,3),('gap99',6,3)]:
    print(metric,'from to paired_deltas_us_by_block median_delta_us')
    pairs = list(zip(levels[start:],levels[start+1:]))
    pairs.extend((levels[start],v) for v in levels[start+2:])
    for a,c in pairs:
        ds = [stats[b,c][index]-stats[b,a][index] for b in '1234']
        print(a,c,*map(us,ds),us(median(ds)))
print('total',sum(r[0] for r in stats.values()),'individual',sum(map(len,rtt.values())),
      'eligible',sum(stats[b,l][0] for b,l in plan if l in levels[3:]),'linked',sum(map(len,gaps.values())))
