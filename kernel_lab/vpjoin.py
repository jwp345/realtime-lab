"""03-AD. Preserve only relative times, counter deltas and anonymous trial names."""
import csv
import gzip
from pathlib import Path
import statistics
import sys
from dispatch import stages


def join(case,host,guest):
    def read(ext):
        with open(f'bin/{case}.{ext}') as f:
            return list(csv.reader(f))
    lohi = [list(map(int,row)) for row in read('sync')]
    low,high = min(x[0] for x in lohi),max(x[1] for x in lohi)
    delta = (low+high)//2
    resp = [int(r[0]) for r in read('data.resp')]
    origin = resp[0]+delta
    vp = [list(map(int,row)) for row in read('vp')[1:]]
    assert vp[0][1]<origin and vp[-1][0]>resp[-1]+delta
    print(case,'offset bounds ns',lohi,'host samples',len(vp),'guest requests',len(resp))
    for a,b,run,base,wait,cnt,dispatch in vp:
        print(case,a-origin,b-origin,run-vp[0][2],base-vp[0][3],wait-vp[0][4],cnt-vp[0][5],
              dispatch-vp[0][6],sep=',',file=host)
    win = [r for r in vp if origin<=r[0]<=resp[-1]+delta]
    d = [y-x for x,y in zip(win[0],win[-1])]
    print('window ns',d[0],'run/base',d[2],d[3],'percent',round(100*d[2]/d[3],3),
          'wait_raw_delta',d[4],'dispatch_delta',d[6])
    print('median start interval ns',statistics.median(y[0]-x[0] for x,y in zip(win,win[1:])),
          'unchanged run',sum(x[2]==y[2] for x,y in zip(win,win[1:])),
          'run delta larger than base delta',sum(y[2]-x[2]>y[3]-x[3] for x,y in zip(win,win[1:])))
    data = read('data')
    phases = [list(map(int,r[1:])) for r in read('data.phases')]
    assert len(data)==len(resp)
    peak = max(phases,key=lambda r:r[2])
    for row in phases:
        i,rx,gap,ep,*parts = row
        assert sum(parts)==gap and int(data[i-1][5])==ep+gap
        print(case,resp[i-1]-resp[0],*row,sep=',',file=guest)
    print('linked',len(phases),'maxgap',peak)
    i,rx,gap,ep,*parts = peak
    left = resp[i-1]+low+ep-1000
    right = resp[i-1]+high+ep+gap+1000
    inside = sum(a>=resp[i-1]+high+ep+1000 and b<=resp[i-1]+low+ep+gap-1000 for a,b,*_ in vp)
    before = max(j for j,r in enumerate(vp) if r[1]<left)
    after = min(j for j,r in enumerate(vp) if r[0]>right)
    print('peak fully contained PDH reads',inside,'bracket width ns',vp[after][1]-vp[before][0],
          'dispatch delta',vp[after][6]-vp[before][6])


if __name__=='__main__':
    with gzip.open('results/03-AD-vp.csv.gz','wt') as host, gzip.open('results/03-AD-go.csv.gz','wt') as guest:
        print('case,begin_ns,end_ns,run,base,wait,count,dispatch',file=host)
        print('case,resp_ns,id,rx,gap,ep_exit,'+','.join(stages)+',read_enter',file=guest)
        for case in sys.argv[1:]:
            join(case,host,guest)
