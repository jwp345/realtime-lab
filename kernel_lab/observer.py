"""03-AI. Run inside a fresh network namespace. Only Go's built-in summary at level 0."""
from contextlib import ExitStack
import hashlib
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess as sp
import sys
import tempfile
from latency import switches,wait_for
from replay import capture
from dispatch import instrument
from getp import marks

levels = ['bare','timeline','packet','kernel','probe','deep','split']
orders = ['0361524','4251630','2514036','6304152']
binary = 'bin/replay/rtt'


def ns(value):
    for unit,scale in [('ns',1),('µs',1000),('ms',1000000),('s',1000000000)]:
        if value.endswith(unit):
            return round(float(value[:-len(unit)])*scale)
    raise ValueError(value)


def run(d,block,level):
    assert os.stat('/proc/self/ns/net').st_ino != os.stat('/proc/1/ns/net').st_ino
    sp.run(['ip','link','set','lo','up'],check=True)
    assert hashlib.sha256(Path(binary).read_bytes()).hexdigest()=='94e8aea54ca39cafa92d37fe28069887257b938462f9b8f56ce8b084a8906c8d'
    env = {k:v for k,v in os.environ.items() if not k.startswith('LAB_')}
    env.update(TRIAL='03-D',MEASURE_RTT='1',LAB_RCVBUF='8192',LAB_SEPARATE='1')
    vm = []
    if level:
        env['LAB_TIMELINE']=str(d)
        vm = [f'-Xlog:gc,safepoint,class+load=info:file={d}/vm:timenanos,tid,tags']
    log,stats = d/'log',d/'stats'
    server = sp.Popen(['java','-Xmx128m','-XX:MaxDirectMemorySize=128m','-Djava.net.preferIPv4Stack=true',
                       *vm,'-cp','bin/ai:server/build/install/server/lib/*','lab.server.Pressure'],
                      env=env,stdout=log.open('w'),stderr=sp.STDOUT)
    cap = None
    rows = []
    try:
        wait_for(log,' READY',server)
        if level:
            echo,bulk = [int(re.search('^'+k+r' (\d+)',log.read_text(),re.M)[1]) for k in ('echo','bulk')]
            assert echo!=bulk
        if level>=2:
            cap = sp.Popen(['tcpdump','--immediate-mode','-s','128','-B','4096','-i','lo','-nn','-tt','-K',
                            '--time-stamp-precision=nano','tcp port 9002'],stdout=(d/'packets').open('w'),stderr=stats.open('w'))
            wait_for(stats,'listening on',cap)
        with ExitStack() as stack:
            if level>=3:
                stack.enter_context(switches(echo,[]))
            os.sched_setaffinity(0,{10})
            if level>=3:
                if level>=5:
                    os.environ['LAB_AH']=env['LAB_AH']='1'
                def probes(inst,exe):
                    return instrument(inst,exe,marks if level==6 else [])
                result = capture(env,binary,rows,probes if level>=4 else None,sys_only=True)
            else:
                exe = d/('rtping'+str(os.getpid()))
                shutil.copy(binary,exe)
                result = sp.check_output([exe],env=env,text=True,timeout=16)
            wait_for(log,'drained=2000',server)
            if level:
                wait_for(log,'SAVED',server)
            assert 'bytes read 32768000' in result
    finally:
        if cap:
            cap.send_signal(signal.SIGINT)
            cap.wait(timeout=4)
        server.terminate()
        server.wait(timeout=4)
    if cap:
        assert '0 packets dropped' in stats.read_text()
    n,p50,p99,peak = re.search(r'n=(\d+) p50=(\S+) p99=(\S+) max=(\S+)',result).groups()
    n=int(n)
    vals=list(map(ns,(p50,p99,peak)))
    stem = Path('bin/ai')/(str(block)+'-'+levels[level])
    gaps = {}
    if level:
        ping = [list(map(int,s.split())) for s in (d/'client').read_text().splitlines()][300:]
        assert len(ping)==n
        ordered=sorted(x[2] for x in ping)
        assert [ordered[(n*p-1)//100] for p in (50,99,100)]==vals
        if level>=3:
            from bisect import bisect_left
            polls=[(t,p) for t,p,s in rows if re.match(r'sys_exit: NR 281 = [1-9]',s)]
            reads=[(t,p) for t,p,s in rows if re.match(r'sys_enter: NR 0 ',s)]
            for i,(a,b,rtt) in enumerate(ping):
                hits=polls[bisect_left(polls,(a,)):bisect_left(polls,(b+1001,))]
                if len(hits)==1:
                    t,p=hits[0]
                    j=bisect_left(reads,(t,))
                    if j<len(reads) and reads[j][0]<=b+1000 and reads[j][1]==p:
                        gaps[i]=reads[j][0]-t
        with stem.with_suffix('.rows').open('w') as f:
            for i,(_,_,rtt) in enumerate(ping):
                print(rtt,gaps.get(i,''),sep=',',file=f)
    print('result',block,levels[level],n,*vals,len(gaps),flush=True)
    stem.with_suffix('.summary').write_text(','.join(map(str,[block,levels[level],n,*vals,len(gaps)]))+'\n')


if __name__=='__main__':
    os.environ.pop('LAB_AH',None)
    if len(sys.argv)==3:
        with tempfile.TemporaryDirectory() as d:
            run(Path(d),int(sys.argv[1]),int(sys.argv[2]))
    else:
        for block,order in enumerate(orders,1):
            for level in map(int,order):
                if not Path(f'bin/ai/{block}-{levels[level]}.summary').exists():
                    sp.run(['unshare','-n',sys.executable,'-Bu',__file__,str(block),str(level)],check=True)
