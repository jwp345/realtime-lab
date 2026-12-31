"""03-W. Correlate HotSpot queue submissions with single-flight echo."""
import csv
import statistics
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

from latency import run, anchor


def trial(case):
    warm = 100 if case.endswith('early') else 300
    os.environ['LAB_WARM'] = str(warm)
    subprocess.run(['ip','link','set','lo','up'],check=True)
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        opts = ['-XX:+UnlockDiagnosticVMOptions','-XX:+LogCompilation',f'-XX:LogFile={d}/jit',
                f'-Xlog:gc=info:file={d}/clock:timenanos,uptimenanos']
        if case.startswith('flat'):
            opts.append('-XX:Tier3LoadFeedback=100000')
        if case.startswith('exclude'):
            opts.append('-XX:CompileCommand=exclude,io/netty/*.*')
        before = anchor()
        run(d,'idle',case,d/'data',opts)
        after = anchor()
        assert abs(after-before)<50000
        mono,up = map(int,re.findall(r'(\d+)ns', (d/'clock').read_text())[:2])
        start = mono-up+(before+after)//2
        rows = list(csv.reader((d/'data').open()))
        ping = [list(map(int,l.split())) for l in (d/'client').read_text().splitlines()]
        tasks = []
        for line in (d/'jit').read_text().splitlines():
            if line.startswith(('<task_queued ', '<nmethod ')):
                fields = dict(re.findall(r"(\w+)='([^']*)'",line))
                if 'method' in fields and 'stamp' in fields:
                    tasks.append((round(float(fields['stamp'])*1e9),line.startswith('<task_queued'),fields))
        if case.startswith('exclude'):
            assert not any(q and f['method'].startswith('io.netty.') for t,q,f in tasks)
        print('case count rtt_ns dispatch_ns echo_ns median41_ns queued installed')
        for n in ([256,384,512,640] if warm==100 else range(508,515)):
            a,b,_ = ping[n-1]
            i = n-warm-1
            nearby = [(t,q,f) for t,q,f in tasks if a-start-500000 <= t <= b-start+500000]
            ids = {f['compile_id'] for _,q,f in nearby if q}
            print(case,n,*[rows[i][j] for j in (5,7,8)],
                  statistics.median(int(r[5]) for r in rows[i-20:i+21]),len(ids),len(nearby)-len(ids))
            if n==512 or warm==100:
                print('window_us', (a-start)//1000, (b-start)//1000)
                for t,q,f in nearby:
                    if q:
                        print('queue', t//1000,f['compile_id'],f.get('count'),f.get('level','4'),*f['method'].split()[:2])


if __name__ == '__main__':
    if len(sys.argv)>1:
        trial(sys.argv[1])
    else:
        for case in ['base1','flat1','exclude1','exclude2','flat2','base2','baseearly','flatearly']:
            subprocess.run(['unshare','-n',sys.executable,'-B',__file__,case],check=True)
