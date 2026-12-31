"""03-U. One fresh idle server per warmup and VM configuration."""
import csv
import gzip
import os
from pathlib import Path
import random
import statistics
import subprocess
import sys
import tempfile

from latency import run

flags = {'default': [], 'int': ['-Xint'], 'high': ['-XX:Tier3InvocationThreshold=800'],
         'freq': ['-XX:Tier0InvokeNotifyFreqLog=10']}


def trial(kind, warm, dest):
    os.environ['LAB_WARM'] = warm
    subprocess.run(['ip', 'link', 'set', 'lo', 'up'], check=True)
    with tempfile.TemporaryDirectory() as tmp:
        run(Path(tmp), 'idle', kind+'-'+warm, dest, flags[kind])


def batch(dest):
    jobs = [(k, str(n)) for k in flags for n in [100, 200, 300, 400]]
    random.Random(512).shuffle(jobs)
    with tempfile.TemporaryDirectory() as tmp, gzip.open(dest, 'wt') as out:
        print('vm,warm,count,id,start_ns,rtt,tx,dispatch,echo,rx,off', file=out)
        for k, w in jobs:
            path = Path(tmp)/'data'
            subprocess.run(['unshare', '-n', sys.executable, '-B', __file__, k, w, str(path)], check=True)
            rows = [[int(x) for x in r[3:10]+r[-1:]] for r in csv.reader(path.open())]
            path.unlink()
            for r in rows:
                print(k, w, int(w)+r[0], *r, sep=',', file=out)
            assert len(rows)+int(w) > 1050
            print('vm warm count id start_ns rtt tx dispatch echo rx off local_median_rtt')
            for n in [510, 512, 1024]:
                i = n-int(w)-1
                print(k, w, n, *rows[i], statistics.median(r[2] for r in rows[i-20:i+21]))


if __name__ == '__main__':
    if len(sys.argv) == 2:
        batch(sys.argv[1])
    else:
        trial(*sys.argv[1:])
