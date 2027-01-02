"""python3 kernel_lab/az/stats.py results/03-AZ"""
import csv
import re
import sys
from collections import defaultdict
from pathlib import Path
from statistics import median

root = Path(sys.argv[1])
for arch in ['X64', 'ARM64']:
    prefix = 'az-' + arch + '-'
    print(arch)
    for group in ['train', 'single', 'c1', 'c2', 'restore', 'restore1']:
        ratios = defaultdict(list)
        for path in sorted((root/(prefix+group)).glob('[123]-*.txt')):
            raw = path.read_text()
            data = raw.split('RUN RESULTS:')[0]
            cores = re.findall(r'(?:one|two): CPU .*?core #(\d+)', data)
            rows = re.findall(r'^\s+([12], [12], [12])\s+([\d,]+).*Acceptable', data, re.M)
            expected = 2 if arch == 'X64' else 1
            assert f'{expected} planned; {expected} passed, 0 failed, 0 soft errs, 0 hard errs' in raw
            assert len(rows) == expected*4 and len(cores) == expected*2
            for i in range(expected):
                counts = {k: int(v.replace(',', '')) for k,v in rows[i*4:i*4+4]}
                retries = counts['1, 2, 2'] + counts['2, 1, 1']
                layout = 'SMT' if cores[i*2] == cores[i*2+1] else 'cores'
                ratios[layout,path.stem[2:]].append(100*retries/sum(counts.values()))
        assert len(ratios)==(2 if group.startswith('restore') else 3)*(2 if arch=='X64' else 1)
        for k,v in sorted(ratios.items()):
            assert len(v)==3
            print(group,*k,round(median(v),2),[round(x,2) for x in v])
    for arm in ['original','refresh']:
        with (root/(prefix+'asm')/(arm+'.csv')).open() as f:
            rows = list(csv.reader(f))
        for t in ['false','true']:
            for g in ['0','1']:
                r = [list(map(int,row[3:])) for row in rows if row[0]==t and row[2]==g]
                n,h,m = zip(*r)
                print(arm,t,g,sum(h),sum(n),round(100*sum(h)/sum(n),2),median(m))
    tcp = defaultdict(list)
    for group in ['tcp', 'tcpCost']:
        with (root/(prefix+group)/'tcp.csv').open() as f:
            for row in csv.reader(f):
                calls,retried,failed,long_tail=map(int,row[-4:])
                assert calls >= retried >= long_tail >= 0 and failed >= retried + 7*long_tail
                tcp[group,row[3],row[4],row[5],row[1]].append([
                    100*retried/calls,failed/calls,100*long_tail/calls,
                    failed/max(1,retried),int(row[8])/int(row[6]),int(row[6])*1e9/int(row[7])])
    assert len(tcp)==14
    for key, values in sorted(tcp.items()):
        assert len(values)==3
        print(*key,*(round(median(col),4) for col in zip(*values)))
