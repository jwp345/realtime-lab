"""Use JVM pairs as observations. Standard library only, Python 3.10+."""
import csv
import itertools
import math
import random
import statistics as st
import sys
from collections import defaultdict
from pathlib import Path

root=Path(sys.argv[1]) if len(sys.argv)>1 else Path('results/03-AW')
def load(name):
    with (root/name).open(encoding='utf-8-sig',newline='') as f:
        return list(csv.DictReader(f))

def save(name,rows):
    with (root/name).open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n')
        w.writeheader()
        w.writerows(rows)

def parse(filename):
    out=defaultdict(list)
    for r in load(filename):
        for k in r:
            if k not in ('case','arm','kind'):
                r[k]=int(r[k])
        assert r['elapsed_ns']>0 and r['p99_ns']<=r['max_ns']
        assert (r['bytes']==0)==(r['case']=='bare')
        assert r['mask']==(5 if r['case']=='narrow' else 4095)
        assert r['replies']==(524288 if r['case']=='natural' else 65536)
        assert 0<=r['sampled']<=1024
        if r['case']!='natural':
            assert r['sampled']==dict(local=4,miss=0).get(r['case'],1)
        assert (r['plain_ok']>0)==(r['case']=='probe' or r['arm'].endswith('-probe'))
        out[r['sequence']].append(r)
    return out

def stats(rows):
    def total(k): return sum(r[k] for r in rows)
    n=total('replies')
    return dict(rps=n*1e9/total('elapsed_ns'),B=total('bytes')/n,
        cpu_ns=total('cpu_ns')/n,p99_us=st.median(r['p99_ns'] for r in rows)/1000,
        gcs=total('gcs'),gc_ms=total('gc_ms'),jit_ms=total('jit_ms'),
        wall_ms=total('elapsed_ns')/1e6,peak_us=max(r['max_ns'] for r in rows)/1000)

def ratio(d):
    return math.exp(st.mean(d))

def interval(d):
    rng=random.Random(317041)
    boot=sorted(ratio(rng.choices(d,k=len(d))) for _ in range(20000))
    return boot[499],boot[19499]

def exact(d,first):
    # Time slots are fixed under the sharp null, labels exchange within pairs.
    # +1 means refresh second, -1 refresh first. Preserve the balanced order.
    assert sum(first)==0
    slots=[v*s for v,s in zip(d,first)]
    values=[]
    for plus in itertools.combinations(range(len(d)),len(d)//2):
        values.append(abs(sum(x if i in plus else -x for i,x in enumerate(slots))))
    return sum(x>=abs(sum(d))-1e-10 for x in values)/len(values)

def compare(case,pairs):
    signs=[1 if a[0]['arm']=='original' else -1 for a,b in pairs]
    arms=[(stats(a),stats(b)) if s==1 else (stats(b),stats(a)) for (a,b),s in zip(pairs,signs)]
    result={'case':case,'pairs':len(pairs)}
    for k in arms[0][0]:
        a,b=zip(*[(x[k],y[k]) for x,y in arms])
        result['old_'+k]=round(st.median(a),3)
        result['new_'+k]=round(st.median(b),3)
    d=[math.log(b['rps']/a['rps']) for a,b in arms]
    lo,hi=interval(d)
    for k,v in dict(ratio=ratio(d),lo=lo,hi=hi,wins=sum(x>0 for x in d),
                    min_ratio=math.exp(min(d)),max_ratio=math.exp(max(d)),
                    original_first=ratio([x for x,s in zip(d,signs) if s==1]),
                    refresh_first=ratio([x for x,s in zip(d,signs) if s==-1])).items():
        result[k]=round(v,5)
    result['primary_p']=round(exact(d,signs),7) if case=='late' else ''
    return result

plan=load('plan.csv')
runs=parse('runs.csv')
assert len(plan)==54 and len(runs)==108
groups=defaultdict(list)
for i,p in enumerate(plan):
    a,b=runs[2*i+1],runs[2*i+2]
    case=p['scenario']
    assert a[0]['arm']==p['first'] and {a[0]['arm'],b[0]['arm']}=={'original','refresh'}
    windows=dict(shared=8,natural=1,large=1).get(case,2)
    for group in a,b:
        assert [r['phase'] for r in group]==list(range(1,windows+1))
        assert all(r['arm']==group[0]['arm'] and r['case']==case and r['pair']==int(p['pair']) for r in group)
    groups[case].append((a,b))
assert len(groups)==8
for case,pairs in groups.items():
    assert sorted(a[0]['pair'] for a,b in pairs)==list(range(1,13 if case=='shared' else 7))
s=groups.pop('shared')
summary=[]
for case,start,end in [('late',4,8),('early',0,4),('first_two',0,2)]+[('w'+str(i+1),i,i+1) for i in range(8)]:
    summary.append(compare(case,[(a[start:end],b[start:end]) for a,b in s]))
for case in sorted(groups):
    summary.append(compare(case,groups[case]))
if (root/'narrow.csv').exists():
    extra=parse('narrow.csv')
    assert len(extra)==12
    pairs=[]
    for i,(x,y) in enumerate(groups['narrow']):
        a,b=extra[2*i+1],extra[2*i+2]
        for base,repeat in [(x,a),(y,b)]:
            assert [r['phase'] for r in repeat]==list(range(1,9))
            assert all(r['case']=='narrow' and r['arm']==base[0]['arm'] and r['pair']==base[0]['pair'] for r in repeat)
        pairs.append((a[4:],b[4:]))
    summary.append(compare('narrow_late',pairs))
if (root/'controls.csv').exists():
    extra=parse('controls.csv')
    assert len(extra)==36
    for case in ['aa','miss','natural']:
        bypair=defaultdict(list)
        for rows in extra.values():
            if rows[0]['case']!=case:
                continue
            n=12 if case=='miss' else 4
            assert [r['phase'] for r in rows]==list(range(1,n+1))
            start=dict(aa=0,miss=8,natural=2)[case]
            bypair[rows[0]['pair']].append(rows[start:])
        assert sorted(bypair)==list(range(1,7))
        for a,b in bypair.values():
            assert {a[0]['arm'],b[0]['arm']}=={'original','refresh'}
        summary.append(compare('aa' if case=='aa' else case+'_late',list(bypair.values())))
save('summary.csv',summary)
primary=[]
for a,b in s:
    old,new=(a,b) if a[0]['arm']=='original' else (b,a)
    x,y=stats(old[4:]),stats(new[4:])
    primary.append(dict(pair=a[0]['pair'],first=a[0]['arm'],old_rps=round(x['rps']),new_rps=round(y['rps']),
                        ratio=round(y['rps']/x['rps'],5),old_p99=x['p99_us'],new_p99=y['p99_us']))
save('primary.csv',primary)
for row in summary:
    print(row['case'],*[row[k] for k in ('ratio','lo','hi','wins','primary_p')])

if (root/'overhead.csv').exists():
    extra=parse('overhead.csv')
    assert len(extra)==36
    results=[]
    modes={}
    for arm in ['original','refresh']:
        orders=[]
        outcomes=[]
        for i in range(1,7):
            triples=[v for v in extra.values() if v[0]['arm']==arm and v[0]['pair']==i]
            assert len(triples)==3 and all(len(v)==2 for v in triples)
            orders.append(tuple(v[0]['case'] for v in triples))
            outcomes.append({v[0]['case']:stats(v)['rps'] for v in triples})
        assert len(set(orders))==6
        modes[arm]=outcomes
        for treatment,baseline in [('probe','std'),('std','bare')]:
            d=[math.log(v[treatment]/v[baseline]) for v in outcomes]
            lo,hi=interval(d)
            results.append(dict(arm=arm,ratio_of=treatment+'_vs_'+baseline,
                ratio=round(ratio(d),5),lo=round(lo,5),hi=round(hi,5),wins=sum(x>0 for x in d)))
    for mode in ['bare','std','probe']:
        d=[math.log(b[mode]/a[mode]) for a,b in zip(modes['original'],modes['refresh'])]
        lo,hi=interval(d)
        results.append(dict(arm=mode,ratio_of='refresh_vs_original',ratio=round(ratio(d),5),
                            lo=round(lo,5),hi=round(hi,5),wins=sum(x>0 for x in d)))
    save('overhead-summary.csv',results)
