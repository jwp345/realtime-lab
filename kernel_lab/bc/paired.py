from statistics import median
from pathlib import Path
import csv
from math import comb

base=Path('results/03-BC')
changes=[]
relative=[]
slot=[]
for root in [base,base/'repeat']:
    for p in sorted(root.glob('bc-*')):
        rows=list(csv.reader((p/'data.csv').open()))
        assert len(rows)==16
        rows.sort(key=lambda r:int(r[0].split('-')[1]))
        tick=[int(r[9])/1024e6 for r in rows]
        hit=[int(r[8])>0 for r in rows]
        if any(hit) and not all(hit):
            relative.append([median(float(r[k]) for r,h in zip(rows,hit) if h)/
                             median(float(r[k]) for r,h in zip(rows,hit) if not h)
                             for k in (9,10,11,16,17)])
        for i in range(15):
            if hit[i] and not hit[i+1]:
                changes.append(tick[i+1]/tick[i])
        keys={}
        for _,run,k,num,hits,t in csv.reader((p/'keys.csv').open()):
            keys.setdefault(run,[]).append((int(hits),int(t)))
        for data in keys.values():
            normal=median(t for h,t in data if not h)
            slot.extend(t/normal for h,t in data if h)
print('slots, slower, median ratio, min, max',len(slot),sum(x>1 for x in slot),median(slot),min(slot),max(slot))
print('VM groups',len(relative),'tick CPU allocation p999 tick99 (median ratio, groups >1)')
for col in zip(*relative):
    print(median(col),sum(x>1 for x in col))
print('hit -> miss adjacent JVMs, faster, median after/before',len(changes),sum(x<1 for x in changes),median(changes))
print('P(X>=26) independent null first run',1-sum(comb(2048,i)*(1/128)**i*(127/128)**(2048-i) for i in range(26)))
