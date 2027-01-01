"""03-AK portable verification. Keep one statistic per JVM, not per request."""
import csv
import gzip
from collections import defaultdict
from pathlib import Path
from statistics import median

root=Path(__file__).resolve().parents[2]/'results'/'03-AK'
paths=sorted(root.glob('*.csv.gz'))
assert len(paths)==6
total=runs=0
for path in paths:
    groups=defaultdict(list)
    with gzip.open(path,'rt') as f:
        for row in csv.DictReader(f):
            groups[int(row['block']),row['mode']].append(row)
    main=path.name.startswith('ubuntu-')
    modes=['off','cold','early','preload','random']+(['prime'] if main else [])
    n=6 if main else 5
    assert len(groups)==n*len(modes)
    print(path.name,'us: mode, first target alloc median [min max], RTT median, next alloc median, setup median, paired > next, n')
    for mode in modes:
        values=[]
        first=[]
        for block in range(1,n+1):
            rows=groups[block,mode]
            assert len(rows)==1100 and all(int(r['id'])==i for i,r in enumerate(rows,1))
            assert len({r['preload_ns'] for r in rows})==1
            assert all(int(r['allocation_ns'])>=0 and int(r['rtt_ns'])>0 for r in rows)
            total+=len(rows)
            runs+=1
            hits=[i for i,r in enumerate(rows,1) if r['type']=='SimpleLeakAwareByteBuf']
            if mode=='random':
                print(' random first2',block,hits[:2],'count',len(hits))
                if len(hits)<2:
                    continue
                i,j=hits[:2]
            else:
                assert hits=={'off':[],'early':[100,523,923]}.get(mode,[523,923]),hits
                i,j=523,923
            if hits:
                first.append(rows[hits[0]-1])
            a,b=rows[i-1],rows[j-1]
            values.append(tuple(int(x)/1000 for x in (a['allocation_ns'],a['rtt_ns'],b['allocation_ns'],a['preload_ns'])))
        alloc,rtt,second,setup=zip(*values)
        print(mode,*(round(x,3) for x in (median(alloc),min(alloc),max(alloc),median(rtt),median(second),median(setup))),
              sum(a>b for a,b in zip(alloc,second)),len(alloc))
        if first:
            print(' first actual sample max alloc/rtt us',*(max(int(row[k]) for row in first)/1000
                                                          for k in ('allocation_ns','rtt_ns')))
print('JVMs',runs,'echoes',total)
