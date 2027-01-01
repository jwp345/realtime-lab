"""Offline check of published relative timestamps without access to private ETLs."""
from bisect import bisect_right
from collections import defaultdict
import csv
import gzip
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1]/'results'
tag = sys.argv[1] if len(sys.argv)>1 else '03-AF'
bounds = {name:(int(a),int(b)) for name,a,b in re.findall(
    r'^(\w+) switches .*? padded (-?\d+) (-?\d+)', (root/(tag+'.txt')).read_text(encoding='utf-8-sig'), re.M)}
pauses = defaultdict(list)
with gzip.open(root/(tag+'-host.csv.gz'),'rt') as file:
    for r in csv.DictReader(file):
        p = pauses[r['case']]
        a,b = int(r['out_ns']),int(r['in_ns'])
        assert a<=b and (not p or p[-1][1]<=a)
        p.append((a,b))
ends = {name:[y for x,y in p] for name,p in pauses.items()}
count = 0
with gzip.open(root/(tag+'-go.csv.gz'),'rt') as file:
    for r in csv.DictReader(file):
        name = r['case']
        a,b = bounds[name]
        origin = int(r['resp_ns'])+int(r['ep_exit'])
        gap = int(r['gap'])
        assert gap==sum(int(r[k]) for k in ('epback','ready','pollback','getp','acquire','execute',
                                             'waitback','retry','read_enter'))
        least = most = 0
        i = bisect_right(ends[name],origin+a)
        while i<len(pauses[name]):
            s,e = pauses[name][i]
            if s>=origin+gap+b:
                break
            least += max(0,min(e,origin+gap+a)-max(s,origin+b))
            most += max(0,min(e,origin+gap+b)-max(s,origin+a))
            i += 1
        assert (least,min(gap,most))==(int(r['off_min']),int(r['off_max']))
        if least>100000:
            print(name,r['id'],gap,least,round(100*least/gap,2))
        count += 1
assert count and set(bounds)==set(pauses)
print('verified',count,'rows')
