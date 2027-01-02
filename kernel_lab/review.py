"""Offline sensitivity checks against the committed measurements. No new trials."""
import csv
import gzip
import re
import statistics as s
from collections import defaultdict
from pathlib import Path

root = Path(__file__).resolve().parents[1] / "results"


def csvrows(path):
    with path.open(encoding="utf-8-sig") as f:
        return list(csv.reader(f))


def med(x):
    return round(s.median(x), 4)


def wins(x):
    return sum(v > 1 for v in x), len(x)


e = [float(x) for x in re.findall(r'p99=([\d.]+)', (root/'03-E.txt').read_text())]
assert len(e) == 9
with gzip.open(root/'03-P.csv.gz','rt') as f:
    runs = defaultdict(list)
    for r in csv.DictReader(f):
        runs[r['mode'],int(r['run'])].append(int(r['rtt_ns']))
for mode in ['C','D']:
    print('P',mode,[round(sorted(v)[(99*len(v)-1)//100]/1000,3)
          for (label,k),v in runs.items() if label==mode])
print('E p99 in execution order',e)
with gzip.open(root/'03-AI-rows.csv.gz','rt') as f:
    a = defaultdict(list)
    for r in csv.DictReader(f):
        if r['level'] in ('kernel','probe','deep','split'):
            a[bool(r['gap_ns'])].append(int(r['rtt_ns']))
for k,v in a.items():
    print('AI matched',k,'n, median, max ns',len(v),med(v),max(v))
q = [r for p in (root/'03-AQ').glob('*/*fixed.quantiles') for r in csvrows(p)]
for kind in ['total','lag']:
    vals=[int(r[-1]) for r in q if r[0]==kind]
    assert len(vals)==21
    print('AQ fixed',kind,'runs, max ns',len(vals),max(vals))

for name in ['runs','controls']:
    with (root/'03-AW'/(name+'.csv')).open() as f:
        rows = list(csv.DictReader(f))
    samples=defaultdict(list)
    for r in rows:
        if r['case']=='natural' and r['phase']=='1':
            samples[r['arm']].append(int(r['sampled']))
    print('AW natural',name,dict(samples),'totals',{k:sum(v) for k,v in samples.items()})
with (root/'03-AX/pairs.csv').open() as f:
    ax=list(csv.DictReader(f))
for key in ['shared-4','isolated-1','shared-1','record-1-16']:
    v=[float(r['ratio']) for r in ax if r['case']==key]
    assert len(v)==8
    loo=[s.geometric_mean(v[:i]+v[i+1:]) for i in range(len(v))]
    print('AX',key,'leave one pair out range',round(min(loo),4),round(max(loo),4))

for stage in ['BB','BE']:
    for alloc in ['unpooled','pooled']:
        for n in (100,1000):
            d=root/('03-'+stage)/f'{stage.lower()}-{alloc}-{n}'
            raw=csvrows(d/('hit.csv' if stage=='BE' else 'data.csv'))
            rows=[r for r in raw if r[2]=='advanced' and r[4]=='hit' and r[1]!='drop']
            pairs=[rows[i:i+2] for i in range(0,len(rows),2)]
            perf=defaultdict(list)
            tail=[]
            for a,b in pairs:
                assert a[0]==b[0] and {a[1],b[1]}=={'original','refresh'}
                old,new=sorted([a,b],key=lambda r:r[1])
                perf[a[1]].append(int(old[9])/int(new[9]))
                tail.append(int(old[16])/int(new[16]))
            print(stage,n,alloc,'refresh/original median by first arm',
                  {k:med(v) for k,v in perf.items()},'throughput wins',wins(sum(perf.values(),[])),
                  'lower p999',wins(tail),'rounds',rows[0][6])
changes=defaultdict(list)
for base in [root/'03-BC',root/'03-BC/repeat']:
    for folder in sorted(base.glob('bc-*')):
        rows=sorted(csvrows(folder/'data.csv'),key=lambda r:int(r[0].split('-')[1]))
        assert len(rows)==16
        for x,y in zip(rows,rows[1:]):
            label=''.join('H' if int(r[8]) else 'M' for r in [x,y])
            changes[label].append(int(y[9])/int(x[9]))
for label,vals in sorted(changes.items()):
    print('BC',label,'n, after/before median, faster',len(vals),med(vals),sum(v<1 for v in vals))

bf=root/'03-BF'
totals=defaultdict(list)
kept=defaultdict(list)
for folder in sorted(bf.glob('bf-barrier-*')):
    for rep in [1,2]:
        matched={}
        for arm in ['original','refresh']:
            p=folder/f'{rep}-{arm}'
            with gzip.open(p.with_suffix('.log.gz'),'rt') as f:
                reports=f.read().split('LEAK: ByteBuf.release()')[1:]
            owners={}
            for r in reports:
                m=re.search(r'Hint: CASE-churn-(\d+)\n',r)
                if m:
                    assert m[1] not in owners
                    owners[m[1]]='lab.Leaks.abandonDelivery(' in r
            order={i:sub for i,sub,last in csvrows(p.with_suffix('.csv'))}
            assert len(owners)==len(order)==2048
            assert owners.keys()==order.keys() and list(order.values()).count('O')==1024
            assert set(order.values())=={'O','R'}
            if matched: assert matched['original'][0]==order
            matched[arm]=order,owners
        for group in ['O','R','all']:
            v=[sum(val for i,val in own.items() if group=='all' or order[i]==group)
               for order,own in matched.values()]
            totals[group].append(v[1]-v[0])
            kept[group].append(v)
for group,v in totals.items():
    assert len(v)==8
    print('BF',group,'original, refresh',list(map(sum,zip(*kept[group]))))
    print('BF submission',group,'refresh-original counts by JVM pair',v,'sum',sum(v))
