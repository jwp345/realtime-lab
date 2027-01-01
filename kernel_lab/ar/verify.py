"""Check the probability interpretation against both archived 03-AP cohorts."""
import csv
from collections import Counter
from pathlib import Path

root=Path(__file__).resolve().parents[2]/'results'/'03-AP'
trials,growth=Counter(),Counter()
for fork in (1,2):
    with (root/f'{fork}-4.csv').open() as source:
        for row in csv.reader(source):
            if row[:3]==['step','4','0']:
                n,t,g=map(int,row[3:])
                trials[n]+=t
                growth[n]+=g
assert sum(trials.values())==144000 and sum(growth.values())==31258
print('existing,attempts,grown,replaced,observed_grow_pct,observed_replace_pct,model_grow_pct,model_replace_pct')
for n,t in sorted(trials.items()):
    g=growth[n]
    p=2**(-min(max(0,n-4),30))
    if n<=4: assert t==g
    print(n,t,g,t-g,*(round(x*100,5) for x in (g/t,1-g/t,p,1-p)),sep=',')
