"""Validate per-buffer balances, empirical link growth and expected lengths."""
import csv
from collections import Counter
from pathlib import Path

root=Path(__file__).resolve().parents[2]/'results'/'03-AP'

def probability(t,n):
    return 2.0**-min(max(0,n-t),30) if t else 0

def expected(t,calls):
    dist={1:1.0}
    for _ in range(calls):
        nxt=Counter()
        for n,p in dist.items():
            g=probability(t,n)
            nxt[n+1]+=p*g
            nxt[n]+=p*(1-g)
        dist=nxt
    return sum((n-1)*p for n,p in dist.items())

print('target,requests,created,in_kept,out_kept,kept,replaced,expected_kept,access_bytes,trace_bytes,worker_bytes')
for t in (0,1,4,8,64):
    total=Counter()
    for fork in (1,2):
        with (root/f'{fork}-{t}.csv').open() as f:
            rows=list(csv.reader(f))
        a,b=rows[:2]
        assert a[0]=='retain' and a[1:4]==['nio','32','0'] and b[3]=='1'
        assert a[15:]==b[15:]
        requests=int(a[4])
        assert requests==2000
        total['requests']+=requests
        total['access']+=int(a[16])
        total['trace']+=int(a[17])
        total['worker']+=int(a[5])
        assert int(a[17])==requests*(68064 if t else 0)
        for i,calls in enumerate((36,6)):
            data=[r for r in rows[2:] if r[2]==str(i)]
            assert all(int(r[1])==t for r in data)
            (balance,)=[r for r in data if r[0]=='balance']
            num,made,kept,lost=map(int,balance[3:])
            assert requests==num and made==kept+lost==num*(calls if t else 0)
            hist={int(r[3]):int(r[4]) for r in data if r[0]=='length'}
            assert sum(hist.values())==num and sum((n-1)*v for n,v in hist.items())==kept
            steps=[tuple(map(int,r[3:])) for r in data if r[0]=='step']
            assert sum(x for n,x,y in steps)==made and sum(y for n,x,y in steps)==kept
            for n,x,y in steps:
                assert 0<=y<=x and (n>t or x==y)
                assert sum(count for length,count in hist.items() if length>n)==y
            total[i]+=kept
            total['lost']+=lost
            total['made']+=made
        assert int(a[15])==requests*(42 if t else 0)
    n=total['requests']
    stats=[total[k]/n for k in ('made',0,1)]
    stats.extend([(total[0]+total[1])/n,total['lost']/n,expected(t,36)+expected(t,6)])
    stats.extend(total[k]/n for k in ('access','trace','worker'))
    print(t,n,*(f'{x:.5f}' for x in stats),sep=',')
