"""03-AJ data packaging and standalone verification. All timings in ns."""
import csv
import gzip
from pathlib import Path
from statistics import median
import sys

root=Path(__file__).resolve().parents[1]
out=root/'results'
main={'base':20,'short':6,'scaled':3,'interp':3,'flat':3}
extra={'detailshort':10,'detailbase':4}
factors=('cold','tracker','record','link','local')
slots={'natural':3,'pair':3,'late':3,'early':3,'none':3,'random':6,'fixed':2,'wrap':2,'track':2,'both':2,
       **{s:2 for s in factors}}
arms={**main,**extra,**slots}
cases={a+str(i):a for a,n in arms.items() for i in range(1,n+1)}
targets={'pair':[523,923],'late':[923,1323],'early':[100,523,923],'none':[],
         **{s:[523,923] for s in ('fixed','track','wrap','both',*factors)}}


def pack():
    with gzip.open(out/'03-AJ.csv.gz','wt') as f, gzip.open(out/'03-AJ-alloc.csv.gz','wt') as g, (out/'03-AJ-stats.csv').open('w') as h:
        print('case,id,start,rtt,write,dispatch,handler,tail,loop,selected,read_in,read_out,write_in,write_out',file=f)
        print('case,count,type,allocation,rtt',file=g)
        print('case,start500,end500',file=h)
        for case,arm in cases.items():
            src=root/'bin/aj'/case
            stat,*lines=src.with_suffix('.csv').read_text().splitlines()
            print(case,stat,sep=',',file=h)
            for line in lines:
                print(case,line+('' if arm in extra else ','*6),sep=',',file=f)
            if arm in slots:
                for line in src.with_suffix('.alloc').read_text().splitlines():
                    print(case,line,sep=',',file=g)


def read(suffix):
    with gzip.open(out/('03-AJ'+suffix+'.csv.gz'),'rt') as f:
        reader=csv.reader(f)
        header=next(reader)
        for row in reader:
            assert len(row)==len(header)
            yield row


if '--pack' in sys.argv:
    pack()
with (out/'03-AJ-stats.csv').open() as f:
    stats={c:(int(x),int(y)) for c,x,y in list(csv.reader(f))[1:]}
assert stats.keys()==cases.keys()
requests={case:[] for case in cases}
alloc={case:[] for case in cases if cases[case] in slots}
for case,*data in read(''):
    i,t,r,w,d,h,z,*m=[int(x) if x else None for x in data]
    assert i==len(requests[case])+1 and r>0 and w>=0 and h>=0
    assert abs(w+d+h+z-r)<50000 and w+d>=0 and h+z>=0
    if cases[case] in extra:
        assert m[1]<=m[2]<=m[3]<=w+d
        if m[4] is not None:
            assert w+d<=m[4]<=m[5]<=w+d+h
    else:
        assert m==[None]*6
    requests[case].append((i,t,r,w,d,h,z,*m))
for case,count,kind,dur,r in read('-alloc'):
    v=alloc[case]
    assert int(count)==len(v)+1 and int(dur)>=0
    v.append((int(count),kind,int(dur),int(r)))

print('runs',len(cases),'postwarm',sum(map(len,requests.values())))
for arms_,name in [(main,'minimal'),(extra,'depth'),(slots,'allocation')]:
    group=[(c,row) for c,rows in requests.items() if cases[c] in arms_ for row in rows]
    print(name,'n',len(group),'max',max(row[2] for c,row in group),'1ms+',sum(row[2]>=10**6 for c,row in group))
    for c,row in group:
        i,t,r,w,d,h,z,*m=row
        if 4000000<=r<5000000 or (name=='depth' and r>=5000000):
            print('tail',c,i,'start',t,'rtt',r,'parts',w,d,h,z,'dispatch_pct',round(100*d/r,2),
                  'before500',t+r<stats[c][0],'selected_to_read',m[2]-m[1] if m[2] is not None else '-')
print('arm runs median_rtt max_rtt count_4_to_5ms')
for arm in arms:
    rows=[r[2] for c,v in requests.items() if cases[c]==arm for r in v]
    print(arm,arms[arm],median(rows),max(rows),sum(4000000<=x<5000000 for x in rows))

print('sample rows: case ordinal allocation_ns rtt_ns')
for c,v in alloc.items():
    arm=cases[c]
    warm=100 if arm=='random' else 300
    assert len(v)==len(requests[c])+warm
    assert [r[3] for r in v[warm:]]==[r[2] for r in requests[c]]
    hits=[r for r in v if r[1]=='SimpleLeakAwareByteBuf']
    if arm in targets:
        assert [r[0] for r in hits]==targets[arm]
    else:
        assert hits
    if hits:
        j,_,duration,rtt=hits[0]
        if j>warm:
            print('first during measurement',c,j-warm,'allocation_pct',round(100*duration/rtt,2))
    print(c,'samples',len(hits),'first3',[(i,d,r) for i,k,d,r in hits[:3]])
for arm in slots:
    sample=[]
    for c,v in alloc.items():
        if cases[c]!=arm:
            continue
        hits=[r for r in v if r[1]=='SimpleLeakAwareByteBuf']
        if hits:
            sample.append([hits[0][2],hits[0][3],hits[1][2]])
        else:
            sample.append([v[522][2],v[522][3],v[922][2]])
    print('medians',arm,'alloc/rtt/second_alloc (none uses 523/923)',*map(median,zip(*sample)))
print('allocation rows including warmup',sum(map(len,alloc.values())))
for arm in ('base','short','scaled','interp','flat'):
    top=[max(row[2] for row in requests[c]) for c in requests if cases[c]==arm]
    print(arm,'max',max(top),'runs with 1ms+',sum(v>=1000000 for v in top))
