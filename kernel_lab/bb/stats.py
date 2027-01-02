from pathlib import Path
from statistics import median
from collections import defaultdict
import csv

data=defaultdict(list)
for p in Path('results/03-BB').glob('bb-*/data.csv'):
    for row in csv.reader(p.open()):
        fork,arm,level,alloc,policy=row[:5]
        clients,n,keys,hits,wall,cpu,b,g,ms,p50,p99,p999,t99,tmax,c,f,h,eight,m=map(int,row[5:])
        assert keys==1 and 0<=hits<=n and p50<=p99<=p999<=tmax and c>=h>=eight
        assert f>=h+7*eight and f>=m
        if level=='simple': assert c==0
        if level=='paranoid' or policy=='hit': assert hits==n
        size=n*clients
        data[clients,alloc,level,policy,arm].append((int(fork),hits,c,f,eight,m,
            size*1e9/wall,cpu/1e3/size,b/size,g,ms,p50/1e6,p99/1e6,p999/1e6,t99/1e6))
assert len(data)==40
print('clients,alloc,level,policy,arm,hits,calls,failures,ge8,max,rps,cpu_us,B,gc,gc_ms,p50_ms,p99_ms,p999_ms,tick99_ms')
for k,v in sorted(data.items()):
    fork,hits,c,f,eight,m,*rest=zip(*v)
    assert sorted(fork)==[1,2,3]
    print(*k,sum(hits),sum(c),sum(f),sum(eight),max(m),*(round(median(x),3) for x in rest),sep=',')
