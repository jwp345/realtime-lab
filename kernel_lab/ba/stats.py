"""Run with python3 kernel_lab/ba/stats.py results/03-BA"""
import csv
import sys
from pathlib import Path
from statistics import median

for arch in ['X64','ARM64']:
    root=Path(sys.argv[1])/('ba-'+arch)
    print(arch)
    with (root/'tcp.csv').open() as f:
        tcp=list(csv.reader(f))
    with (root/'workers.csv').open() as f:
        workers=list(csv.reader(f))
    assert len(tcp)==32 and len(workers)==96
    for kind,mode in [('shared','stock'),('shared','count'),('shared','timed'),('local','timed')]:
        for arm in ['original','refresh']:
            label=arm+'-'+mode
            group=[r for r in tcp if r[1]==label and r[4]==kind]
            assert sorted(r[0] for r in group)==list('1234')
            print(kind,label,'rps',round(median(int(r[6])*1e9/int(r[7]) for r in group)),
                  'batch99_us',round(median(int(r[10])/1000 for r in group),1))
            if mode=='stock':
                continue
            allrows=[]
            for fork in '1234':
                rs=[list(map(int,r[4:])) for r in workers if r[:3]==[fork,label,kind]]
                assert len(rs)==4 and all(r[0]==196608 and r[0]>=r[1]>=r[3]>=r[4]>=0 for r in rs)
                assert all(r[2]>=r[1]+7*r[3]+92*r[4] for r in rs)
                if kind=='local':
                    assert all(r[2]==0 for r in rs)
                allrows.extend(rs)
                if mode=='timed':
                    assert all(r[18]<=r[19]<=r[20]<=r[8] and r[11]>=max(r[7],r[10]) for r in rs)
                    print(' fork',fork,'maxRetries',[r[5] for r in rs],
                          'p999_ns',[r[20] for r in rs],
                          'common%',round(100*min(r[15] for r in rs)/max(r[15] for r in rs),2),
                          'min10ms',min(r[16] for r in rs))
            cols=list(zip(*allrows))
            print(' F/C',round(sum(cols[2])/sum(cols[0]),4),'8+',sum(cols[3]),'100+',sum(cols[4]),
                  'workers100+',sum(v>0 for v in cols[4]),
                  'max',max(cols[5]),'workerMaxMedian',median(cols[5]))
            if mode=='timed':
                for k in [5,8,11]:
                    print(' extreme',k,max(allrows,key=lambda r:r[k])[5:14])
                print(' worker median p50/p99/p999 ns',*(median(c) for c in cols[18:21]),
                      'worker p999 range',min(cols[20]),max(cols[20]))
