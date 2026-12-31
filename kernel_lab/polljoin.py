"""03-X. Split network waiting at Go's linux.EpollWait boundaries."""
from bisect import bisect_left
import csv
import gzip
from pathlib import Path
import re
import statistics
import sys
import io

from receive import analyze


def join(path, out):
    buf = io.StringIO()
    analyze(path,buf)
    buf.seek(0)
    origin = int((path/'origin').read_text())
    offset = int((path/'offset').read_text())
    with (path/'events').open() as events:
        reader = next(re.search(r' G=(\d+) ', line)[1] for line in events if 'Message="reader"' in line)
        ends = [int(re.search(r'Time=(\d+)', line)[1])+offset for line in events
                if 'RegionEnd' in line and 'Type="spin"' in line]
    gaps = []
    calls = []
    for line in (path/'poll').read_text().splitlines():
        tag,g,a,b,ms = line.split()
        assert tag=='LABPOLL'
        if g==reader:
            calls.append((int(b)+offset,int(a)+offset,int(ms)))
    calls.sort()
    groups = [[],[]]
    for row,raw in zip(csv.reader(buf),csv.reader((path/'data').open())):
        i,rx = int(row[1]),int(row[3])
        assert i==int(raw[3])
        resp = origin+sum(map(int,raw[4:5]+raw[6:9]))
        parts = ['']*6
        if row[5]=='1' and int(row[6])<=0<=int(row[7]) and int(row[9])>=0:
            ready = int(row[7])
            matches = calls[bisect_left(calls,(resp,)):bisect_left(calls,(resp+ready+1,))]
            if len(matches)==1:
                leave,enter,ms = matches[0]
                before = max(0,enter-resp)
                inside = leave-max(resp,enter)
                after = resp+ready-leave
                assert before+inside+after+int(row[8])+int(row[9])==rx
                gap = ''
                if path.name=='idle-1-1' and i%20==0 and int(row[4])>0:
                    hits = [e for e in ends if resp<=e<=resp+rx]
                    if len(hits)==1:
                        gap = enter-hits[0]
                        gaps.append(gap)
                parts = [enter-resp,ms,before,inside,after,gap]
                groups[int(i%20==0)].append([i,rx,before,inside,after,int(row[8]),int(row[9]),ms,enter-resp])
        print(*row,*parts,sep=',',file=out)
    if gaps:
        print('P1 enter minus spin end ns [n min median max]',len(gaps),min(gaps),statistics.median(gaps),max(gaps))
    for j,g in enumerate(groups):
        print(path.name,'target',j,'matched',len(g),'poll_after_response',sum(r[8]>0 for r in g),
              'timeout_zero',sum(r[7]==0 for r in g),'before_ge_800us',sum(r[2]>=800000 for r in g))
        print('median ns [rx before inside after runnable tail]',[statistics.median(r[k] for r in g) for k in range(1,7)])
        print('max_rx [id rx before inside after runnable tail waitms enter_rel]',max(g,key=lambda r:r[1]))


if __name__=='__main__':
    with gzip.open(sys.argv[2],'wt') as out:
        print('case,id,rtt,rx,spin_overlap,waits,park_rel,ready_rel,runnable,tail,enter_rel,waitms,before,inside,after,spin_end_to_enter',file=out)
        for path in sorted(Path(sys.argv[1]).iterdir()):
            join(path,out)
