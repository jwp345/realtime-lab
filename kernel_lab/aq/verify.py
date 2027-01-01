"""Validate each nearest-rank result against microsecond histograms and summarize GC windows."""
import csv
from pathlib import Path
import re
from statistics import median

import sys
root=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[2]/'results'/'03-AQ'
headers=['rps','rtt50_us','rtt99_us','rtt999_us','lag99_us','lag999_us','total99_us','total999_us',
         'alloc_B_req','gc_count','gc_ms','pause_count','pause_sum_ms','pause_max_ms','gc_per_million','pause_ms_per_million']
print('suite,arm,phase,fork,'+','.join(headers))
for suite,arms in [('levels',['DISABLED','SIMPLE','ADVANCED','PARANOID']),('controls',['PARANOID','REF','ZERO'])]:
    for arm in arms:
        for phase in ('fixed','busy'):
            values=[]
            for f in (1,2,3):
                base=root/suite/f'{f}-{arm}'
                lines=list(csv.reader(base.with_suffix('.csv').read_text().splitlines()))
                assert [r[1] for r in lines]==['warm','settle','fixed','busy']
                row,=[r for r in lines if r[1]==phase]
                assert row[0]==(arm if suite=='levels' else 'PARANOID')
                n,ns,start,end,b,count,ms=map(int,row[2:])
                assert (n==96000 if phase=='fixed' else ns>=6000000000)
                assert abs(end-start-ns/1e6)<100 and b>0
                prefix=str(base)+'-'+phase
                q={r[0]:list(map(int,r[1:])) for r in csv.reader(Path(prefix+'.quantiles').read_text().splitlines())}
                hist={m:[] for m in q}
                with open(prefix+'.hist') as h:
                    for m,us,num in csv.reader(h): hist[m].append((int(us),int(num)))
                for m,v in hist.items():
                    assert sum(x[1] for x in v)==n and v==sorted(v)
                    pos=0
                    ranks=[(n*t+999)//1000 for t in (500,990,999,1000)]
                    for us,num in v:
                        for rank,actual in zip(ranks,q[m]):
                            if pos<rank<=pos+num: assert us==(actual+999)//1000
                        pos+=num
                gc=base.with_suffix('.gc').read_text()
                assert 'Using G1' in gc
                pauses=[float(d) for ts,d in re.findall(r'\[(\d+)ms\].*?Pause .*? ([0-9.]+)ms',gc) if start<int(ts)<=end]
                assert count==len(pauses), (base,phase,count,len(pauses))
                r,l,t=q['rtt'],q['lag'],q['total']
                data=[n*1e9/ns,*[x/1000 for x in (r[0],r[1],r[2],l[1],l[2],t[1],t[2])],
                      b/n,count,ms,len(pauses),sum(pauses),max(pauses,default=0),count*1e6/n,sum(pauses)*1e6/n]
                values.append(data)
                print(suite,arm,phase,f,*(round(x,3) for x in data),sep=',')
            print(suite,arm,phase,'median',*(round(median(v),3) for v in zip(*values)),sep=',')
