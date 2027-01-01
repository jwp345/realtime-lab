"""Check forced interleavings, allocation identities and independent original-JAR controls."""
import csv
from pathlib import Path
from statistics import median
import sys

root=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[2]/'results'/'03-AS'
def read(folder,fork,mode):
    with (folder/f'{fork}-{mode}.csv').open() as f:
        for row in csv.DictReader(f):
            assert row['mode']==mode
            yield {k:(int(v) if k not in ('shape','mode','hist') else v) for k,v in row.items()}

def check(folder):
    rows={}
    for mode in ('probe','plain'):
        for f in range(1,4):
            batch=list(read(folder,f,mode))
            assert len(batch)==12
            for r in batch:
                shape,n=r['shape'],r['calls']
                if shape=='forced':
                    assert r['hints']==3 and r['kept']==2 and r['dropped']==0
                    if mode=='probe': assert (r['made'],r['ok'],r['failed'])==(3,2,1)
                    continue
                if shape=='closing':
                    assert r['hints']==1
                    if mode=='probe': assert (r['made'],r['ok'],r['failed'])==(1,0,1)
                    continue
                assert r['depth']==4+r['extra'] and n==r['threads']*40000
                assert n==r['kept']+r['dropped']
                unit=48+688*((r['depth']+31)//32)
                if mode=='probe':
                    assert r['ok']==n and r['made']==r['failed']+n
                    hist=dict(tuple(map(int,item.split(':'))) for item in r['hist'].split('|') if item)
                    assert sum(hist.values())==n and hist.get(0,0)==r['first']
                    retries=sum(k*v for k,v in hist.items())
                    assert retries<=r['failed']<=retries+hist.get(1024,0)*max(0,r['max']-1024)
                    assert max(hist)==min(1024,r['max'])
                    assert r['made']*unit==r['bytes'],(f,r['threads'],r['made']*unit-r['bytes'])
                    if shape=='private' or r['threads']==1: assert r['failed']==0
                key=(r['threads'],r['depth'],shape,mode)
                rows.setdefault(key,[]).append(r)
    assert len(rows)==20 and all(len(v)==3 for v in rows.values())
    return rows

print('cohort,threads,depth,shape,plain_Bop,probe_Bop,plain_Mops,probe_Mops,attempts_per_call,fail_pct_of_attempts,affected_pct_of_calls,max_retry,extra_Bop')
for folder in ([root/'first',root] if (root/'first').exists() else [root]):
    data=check(folder)
    for n,d,s,m in data:
        if m!='probe': continue
        p=data[n,d,s,'probe']
        a=data[n,d,s,'plain']
        rates=[median(x['bytes']/x['calls'] for x in z) for z in (a,p)]
        rates.extend(median(1e3*x['calls']/x['ns'] for x in z) for z in (a,p))
        rates.extend([median(x['made']/x['calls'] for x in p),
                      median(100*x['failed']/x['made'] for x in p),
                      median(100*(1-x['first']/x['calls']) for x in p),
                      max(x['max'] for x in p),rates[1]-(736 if d==4 else 1424)])
        label=('first' if folder!=root else 'second') if (root/'first').exists() else 'rerun'
        print(label,n,d,s,*(round(v,4) for v in rates),sep=',')

for mode in ('bytes','hint','nostack'):
    for fork in (1,2,3):
        batch=list(read(root,fork,mode))
        assert len(batch)==8
        for r in batch:
            assert r['unit']==(48 if mode=='nostack' else 736)
            assert r['attempts']*r['unit']==r['bytes']
            assert r['n']==80000 and r['excluded']<100
            assert 0<=r['ge1000']<=r['ge100']<=r['affected']<=r['attempts']-r['n']+r['excluded']
            assert r['p50_ns']<=r['p99_ns']<=r['p999_ns']<=r['max_ns']
            if r['shape']=='private': assert r['affected']==0

for fork in (1,2,3):
    folder=root/'views' if (root/'views').exists() else root
    with (folder/f'{fork}-views.csv').open() as f:
        batch=list(csv.DictReader(f))
    assert sorted(x['mode'] for x in batch)==['duplicate','retain','retainedDuplicate']
    for r in batch:
        separate=r['mode']=='retainedDuplicate'
        assert int(r['tracker_count'])==(4 if separate else 1)
        assert int(r['touches'])==320000
        assert int(r['bytes'])==736*int(r['callbacks']) and int(r['residual'])==0
        assert (r['touches']==r['callbacks'])==separate
