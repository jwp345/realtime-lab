from pathlib import Path
from statistics import median
from collections import defaultdict
import csv

for tool in ('plain','jfr','async'):
    root=Path('results/03-BD')/('bd-'+tool)
    groups=defaultdict(list)
    for r in csv.reader((root/'data.csv').open()):
        cfg=r[0].split('-')[1]
        assert int(r[8])==(0 if cfg=='miss4' else 2048)
        groups[cfg].append((int(r[9])/2048e6,int(r[10])/204800e3,int(r[11])/204800,int(r[16])/1e6))
    assert len(groups)==3
    for k,v in sorted(groups.items()):
        assert len(v)==3
        print(tool,k,'tick_ms cpu_us B p999_ms',*(round(median(x),3) for x in zip(*v)))
    if tool=='plain': continue
    samples=defaultdict(lambda:[0]*6)
    seen=set()
    for run,event,*row in csv.reader((root/'stacks.csv').open()):
        seen.add(run)
        key=(run.split('-')[1],event)
        samples[key]=[a+int(b) for a,b in zip(samples[key],row)]
    assert len(seen)==9
    for (k,event),v in sorted(samples.items()):
        print(tool,k,event,*v,'record%',round(100*v[1]/v[0],2))
