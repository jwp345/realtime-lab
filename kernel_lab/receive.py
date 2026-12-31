"""03-V. Join Go runtime network waits with 03-P packet boundaries."""
import csv
from bisect import bisect_left
import gzip
import os
from pathlib import Path
import re
import statistics
import subprocess
import sys
import tempfile

from latency import anchor, run


def trial(path, mode, procs, work):
    subprocess.run(['ip', 'link', 'set', 'lo', 'up'], check=True)
    os.environ.update(GOMAXPROCS=procs, LAB_COMPETE=work, LAB_TRACE=str(path/'go.trace'))
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        before = anchor()
        run(d, mode, path.name, path/'data')
        if (d/'poll').exists():
            (path/'poll').write_bytes((d/'poll').read_bytes())
        after = anchor()
        assert abs(before-after) < 50000
        (path/'offset').write_text(str((before+after)//2))
        (path/'origin').write_text((d/'client').read_text().splitlines()[300].split()[0])


def batch(root):
    for mode, procs, work in [('idle',1,0), ('idle',1,1), ('idle',2,1), ('D2',2,0)]:
        path = root/f'{mode}-{procs}-{work}'
        path.mkdir()
        subprocess.run(['unshare','-n',sys.executable,'-B',__file__,str(path),mode,
                        str(procs),str(work)],check=True)


def analyze(path, out):
    offset = int((path/'offset').read_text())
    origin = int((path/'origin').read_text())
    events, spins = [], []
    reader = None
    for line in (path/'events').open():
        if 'Message="reader"' in line:
            reader = re.search(r' G=(\d+) ', line)[1]
        if 'Type="spin"' in line:
            t = int(re.search(r'Time=(\d+)', line)[1])+offset
            if 'RegionBegin' in line:
                start = t
            else:
                assert 'RegionEnd' in line
                spins.append((start,t))
        if reader and f' GoID={reader} ' in line:
            m = re.search(r'Time=(\d+) GoID=\d+ (\S+) Reason="([^"]*)"', line)
            old, new = m[2].split('->')
            if old == new:  # state restated at a trace generation boundary
                continue
            events.append((int(m[1])+offset,m[2],m[3]))
    assert reader and events == sorted(events)
    rows = []
    for row in csv.reader((path/'data').open()):
        i,a,rtt,tx,dispatch,echo,rx = map(int,row[3:10])
        a += origin
        resp = a+tx+dispatch+echo
        b = resp+rx
        waits = [j for j in range(bisect_left(events,(a,)),bisect_left(events,(b,)))
                 if events[j][1:] == ('Running->Waiting','network')]
        overlap = sum(max(0,min(e,b)-max(s,resp)) for s,e in spins)
        parts = ['', '', '', '']
        if len(waits) == 1:
            (park,_,_), (ready,y,_), (run,z,_) = events[waits[0]:waits[0]+3]
            assert (y,z) == ('Waiting->Runnable','Runnable->Running')
            parts = [park-resp,ready-resp,run-ready,b-run]
            assert sum(parts[1:]) == rx
        rows.append([i,rtt,rx,overlap,len(waits),*parts])
        print(path.name,*rows[-1],sep=',',file=out)
    for target in [False,True]:
        group = [r for r in rows if (r[0]%20==0)==target]
        valid = [r for r in group if r[4]==1 and r[5]<=0<=r[6] and r[8]>=0]
        print(path.name,'target',int(target),'n',len(group),'one_wait_covering_response',len(valid),
              'overlap',sum(r[3]>0 for r in group),'rx_ge_800us',sum(r[2]>=800000 for r in group))
        print('median [rtt rx spin ready_after_packet runnable tail] ns',
              [statistics.median(r[j] for r in valid) for j in (1,2,3,6,7,8)])
        print('max_rx_valid [id rtt rx spin waits park_rel ready_rel runnable tail]',max(valid,key=lambda r:r[2]))


if __name__ == '__main__':
    root = Path(sys.argv[1])
    if len(sys.argv) == 3:
        with gzip.open(sys.argv[2], 'wt') as out:
            print('case,id,rtt,rx,spin_overlap,waits,park_rel,ready_rel,runnable,tail',file=out)
            for path in sorted(root.iterdir()):
                analyze(path,out)
    elif len(sys.argv) == 2:
        batch(root)
    else:
        trial(root, *sys.argv[2:])
