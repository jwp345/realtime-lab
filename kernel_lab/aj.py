"""03-AJ. No tracing, no capture. One server and client per private namespace."""
import os
from pathlib import Path
import re
import shutil
import subprocess as sp
import sys
import tempfile
import time


def wait(log,marker,server):
    for _ in range(800):
        if marker in log.read_text():
            return
        if server.poll() is not None:
            break
        time.sleep(.01)
    raise RuntimeError(log.read_text()[-500:])


def trial(case,d):
    assert os.stat('/proc/self/ns/net').st_ino!=os.stat('/proc/1/ns/net').st_ino
    sp.run(['ip','link','set','lo','up'],check=True)
    env = {k:v for k,v in os.environ.items() if not k.startswith('LAB_')}
    env.update(TRIAL='03-D',MEASURE_RTT='1',LAB_RCVBUF='8192',LAB_SEPARATE='1',AJ_DIR=str(d))
    log = d/'log'
    arm=re.match('[a-z]+',case)[0]
    factor=arm in ('tracker','record','link','local','cold')
    merged=factor or arm in ('random','fixed','wrap','track','both')
    group=arm
    if merged:
        arm='natural' if group=='random' else 'pair'
    depth=arm.startswith('detail')
    if depth:
        arm=arm[len('detail'):]
    slot=arm in ('natural','pair','late','early','none','disabled')
    forced=slot and arm not in ('natural','disabled')
    extra=('bin/aj-force:' if forced else '')+('bin/aj-slot:' if slot else '')
    mode=arm
    if slot:
        arm='base'
    if merged:
        extra='bin/aj-fixed:' if forced else 'bin/aj-random:'
        if factor:
            extra='bin/aj-factor:'
            if group=='local':
                shutil.copytree('bin/aj-factor',d/'classes')
                extra=str(d/'classes')+':'
        if not forced:
            arm='short'
    warm=100 if arm in ('short','flat') else 300
    opts={'base':[], 'short':[], 'interp':['-Xint'], 'scaled':['-XX:CompileThresholdScaling=2.0'],
          'flat':['-XX:Tier3LoadFeedback=100000']}[arm]
    if forced:
        opts=['-Daj.sample='+mode]
        if merged:
            opts.append('-Daj.preload='+group)
    if mode=='disabled':
        opts=['-Dio.netty.leakDetection.level=disabled']
    server = sp.Popen(['java',*opts,'-Xmx128m','-XX:MaxDirectMemorySize=128m','-Djava.net.preferIPv4Stack=true',
                       '-cp',extra+('bin/aj-depth:' if depth else '')+('' if merged else 'bin/aj:')+
                       'server/build/install/server/lib/*','lab.server.Pressure'],
                      env=env,stdout=log.open('w'),stderr=sp.STDOUT)
    try:
        wait(log,' READY',server)
        env['LAB_TIMELINE']=str(d)
        os.sched_setaffinity(0,{10})
        exe=d/'rtping'
        shutil.copy('bin/aj/short' if warm==100 else 'bin/aj/rtt',exe)
        result=sp.check_output([exe],env=env,text=True,timeout=16)
        wait(log,'drained=2000',server)
        wait(log,'AJ_DONE',server)
        assert 'bytes read 32768000' in result
    finally:
        server.terminate()
        server.wait(timeout=4)
    def load(name):
        return [list(map(int,s.split())) for s in (d/name).read_text().splitlines()]
    ping=load('client')
    if slot:
        stat,*raw=(d/'echo').read_text().splitlines()
        stats=list(map(int,stat.split()))
        echo=[list(map(int,s.split()[:-1])) for s in raw]
        types=[s.split()[-1].split('.')[-1] for s in raw]
        with open('bin/aj/'+case+'.alloc','x') as f:
            for j,((c,h,x,y),kind) in enumerate(zip(echo,types),1):
                assert x<=y<=c
                print(j,kind,y-x,ping[j-1][2],sep=',',file=f)
        print('samples',case,[(j+1,echo[j][3]-echo[j][2],ping[j][2]) for j,k in enumerate(types) if 'LeakAware' in k][:4])
        echo=[r[:2] for r in echo]
    else:
        stats,*echo=load('echo')
    assert len(echo)==len(ping)==warm+int(re.search(r'n=(\d+)',result)[1])
    zero=ping[warm][0]
    rows=[]
    for i,((a,e,r,b),(c,h,*marks)) in enumerate(zip(ping[warm:],echo[warm:]),1):
        assert a<=b<=e and a<=c<=h and c<=e and abs(e-a-r)<50000
        assert len(marks)==(6 if depth else 0)
        rows.append([i,a-zero,r,b-a,c-b,h-c,e-h,*[v-a if v else '' for v in marks]])
    with open('bin/aj/'+case+'.csv','x') as f:
        print(stats[0]-zero,stats[1]-zero,sep=',',file=f)
        for row in rows:
            print(*row,sep=',',file=f)
    print(case,len(rows),'stats',stats[0]-zero,stats[1]-stats[0],'max',max(rows,key=lambda x:x[2]),
          '>=1ms',sum(x[2]>=1000000 for x in rows),flush=True)


if __name__=='__main__':
    if sys.argv[1]=='one':
        with tempfile.TemporaryDirectory() as folder:
            trial(sys.argv[2],Path(folder))
    else:
        for i in range(1,int(sys.argv[2])+1):
            case=sys.argv[1]+str(i)
            assert re.fullmatch('[a-z]+[0-9]+',case)
            if not Path('bin/aj/'+case+'.csv').exists():
                sp.run(['unshare','-n',sys.executable,'-Bu',__file__,'one',case],check=True)
