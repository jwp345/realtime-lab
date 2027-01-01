"""03-AB: change competitor CPU only. Original Go binary in both arms."""
import gzip
import os
from pathlib import Path
import subprocess as sp
import sys
import tempfile
from replay import capture, analyze
from latency import run


def trial(case,dest,instrument=None,report=None):
    sp.run(['ip','link','set','lo','up'],check=True)
    rows = []
    def client(env):
        mask = os.sched_getaffinity(0)
        assert len(mask)>=2
        cpu,other = sorted(mask)[-2:]
        if case.startswith('quiet'):
            print('client cpu',cpu,'no competitor')
            try:
                os.sched_setaffinity(0,{cpu})
                return capture(env,'bin/replay/rtt',rows,instrument)
            finally:
                os.sched_setaffinity(0,mask)
        target = cpu if case.startswith(('same','detail')) else other
        print('client cpu',cpu,'competitor cpu',target)
        gate = str(Path(env['LAB_TIMELINE'])/'go')
        with sp.Popen(['taskset','-c',str(target),sys.executable,'-c',
                       'import os,sys,time; open("/proc/self/comm","w").write("rtpeer"); end=time.monotonic()+25; print("ready",flush=True)\n'
                       'while os.getenv("LAB_ETW") and not os.path.exists(sys.argv[1]) and time.monotonic()<end: time.sleep(.01)\n'
                       'while time.monotonic()<end: pass',gate],
                      stdout=sp.PIPE,text=True) as busy:
            try:
                assert busy.stdout.readline().strip()=='ready'
                os.sched_setaffinity(0,{cpu})
                result = capture(env,'bin/replay/rtt',rows,instrument)
                assert busy.poll() is None
                return result
            finally:
                os.sched_setaffinity(0,mask)
                busy.terminate()
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        run(d,'D2',case,d/'data',replay=client)
        analyze(d,case,rows,dest)
        if report:
            report(d,case,rows,dest)
        if case.startswith('detail'):
            from slowpath import explain
            explain(d,case,rows)


if __name__=='__main__':
    if len(sys.argv)==3:
        trial(*sys.argv[1:])
    else:
        with tempfile.TemporaryDirectory() as tmp:
            dest = Path(tmp)/'rows'
            dest.write_text('case,id,rtt,rx,write_exit,read_enter,read_exit,tail,polls,ep_enter,ep_exit,same_tid,wake,switch_in\n')
            cases = (['detail-'+str(i) for i in range(1,7)] if 'detail' in sys.argv[1] else
                     ['apart-1','same-1','same-2','apart-2','apart-3','same-3'])
            for case in cases:
                sp.run(['unshare','-n',sys.executable,'-B',__file__,case,str(dest)],check=True)
                with gzip.open(sys.argv[1],'wb') as out:
                    out.write(dest.read_bytes())
