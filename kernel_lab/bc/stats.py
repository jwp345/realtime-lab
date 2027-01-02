from pathlib import Path
from statistics import median
from collections import defaultdict
import csv
import sys

matched=[]
instances=defaultdict(list)
print('id hits key_mean_ms other_median_ms ratio same_slot_ratio tick_mean_ms')
for p in sorted(Path(sys.argv[1] if len(sys.argv)>1 else 'results/03-BC').glob('bc-*')):
    slots=defaultdict(dict)
    for _,run,k,num,hits,elapsed in csv.reader((p/'keys.csv').open()):
        assert num=='64' and hits in ('0','64')
        slots[run][k]=(int(hits)>0,int(elapsed)/64000000)
    assert len(slots)==16
    for r in csv.reader((p/'data.csv').open()):
        run=r[0]
        a=slots[run]
        assert len(a)==16 and int(r[8])==64*sum(h for h,t in a.values())
        hits=sum(h for h,t in a.values())
        tick=int(r[9])/1024e6
        instances[p.name,hits>0].append([tick,int(r[10])/102400e3,int(r[11])/102400,int(r[16])/1e6,int(r[17])/1e6])
        if hits:
            baseline=median(t for h,t in a.values() if not h)
            for k,(hit,t) in a.items():
                if not hit: continue
                other=median(s[k][1] for s in slots.values() if not s[k][0])
                matched.append((t,baseline,t/baseline,t/other))
                print(run,hits,*(round(v,3) for v in (*matched[-1],tick)))
    assert sum(len(instances[p.name,h]) for h in (True,False))==16
print('tracked slots',len(matched))
if matched: print('paired medians',*(round(median(x),3) for x in zip(*matched)))
assert len(instances)==16
for hit in (False,True):
    rows=[r for (p,h),values in instances.items() if h==hit for r in values]
    if rows:
        print('hit',hit,'JVMs',len(rows),'tick_ms CPU_us B p999_ms tick99_ms',
              *(round(median(x),3) for x in zip(*rows)))
for p in sorted(set(k for k,h in instances)):
    if instances[p,True] and instances[p,False]:
        print(p,'tick_ms miss/hit',*(round(median(x[0] for x in instances[p,h]),3) for h in (False,True)))
