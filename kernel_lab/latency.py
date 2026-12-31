"""03-P. Join single-flight echo RTTs to loopback packets and Worker tasks."""
from contextlib import contextmanager
import os
from pathlib import Path
import re
import signal
import subprocess as sp
import sys
import tempfile
import time

from probes import ROOT


def wait_for(path, marker, proc):
    for _ in range(600):
        if marker in path.read_text():
            return
        if proc.poll() is not None:
            break
        time.sleep(.01)
    raise RuntimeError(path.read_text()[-600:])


def anchor():
    # Choose the shortest bracket around a realtime sample.
    samples = []
    for _ in range(40):
        a = time.monotonic_ns()
        wall = time.time_ns()
        b = time.monotonic_ns()
        samples.append((b-a, wall-(a+b)//2))
    return min(samples)[1]


@contextmanager
def switches(tid, spans):
    inst = ROOT / 'instances' / ('rtlab_latency_' + str(os.getpid()))
    inst.mkdir()
    event = inst / 'events/sched/sched_switch'
    try:
        (inst/'tracing_on').write_text('0')
        (inst/'trace_clock').write_text('mono')
        name = 'rtEcho' + str(tid)
        (event/'filter').write_text(f'prev_comm == "{name}" || next_comm == "{name}"')
        (event/'enable').write_text('1')
        offset = anchor()
        (inst/'tracing_on').write_text('1')
        yield offset
        (inst/'tracing_on').write_text('0')
        drift = anchor()-offset
        data = (inst/'trace').read_text()
        entries, written = re.search(r'entries-in-buffer/entries-written:\s*(\d+)/(\d+)', data).groups()
        assert int(entries) == int(written) > 0 and abs(drift) < 50000, (entries, written, drift)
        print('sched_switch', entries, 'anchor_drift_ns', drift)
        out = None
        for line in data.splitlines():
            m = re.search(r'(\d+)\.(\d+): sched_switch: .*prev_comm=(\S+).*next_comm=(\S+)', line)
            if m:
                t = int(m[1])*10**9 + int(m[2].ljust(9, '0')) + offset
                if m[3] == name:
                    out = t
                elif m[4] == name and out is not None:
                    spans.append((out, t))
                    out = None
        assert spans
    finally:
        (event/'enable').write_text('0')
        inst.rmdir()


def run(d, mode, run_id, output, jvm=(), observer=None, replay=None):
    assert os.stat('/proc/self/ns/net').st_ino != os.stat('/proc/1/ns/net').st_ino
    env = dict(os.environ, TRIAL='idle' if mode == 'idle' else '03-'+mode[0],
               MEASURE_RTT='1', LAB_TIMELINE=str(d), LAB_RCVBUF='8192',
               LAB_SEPARATE=str(int(mode.endswith('2'))), LAB_QUIET=str(int(mode.endswith('q'))),
               LAB_PRELINK=str(int(mode.endswith('w'))))
    log, stats = d/'log', d/'stats'
    server = sp.Popen(['java',*jvm,'-Xmx128m','-XX:MaxDirectMemorySize=128m',
                       '-Djava.net.preferIPv4Stack=true',
                       f'-Xlog:gc,safepoint,class+load=info:file={d}/vm:timenanos,tid,tags',
                       '-cp',('bin/replay:' if replay else '')+'server/build/install/server/lib/*','lab.server.Pressure'],
                      stdout=log.open('w'), stderr=sp.STDOUT, env=env)
    cap = None
    off = []
    try:
        wait_for(log, ' READY', server)
        echo, bulk = (int(re.search('^'+key+r' (\d+)', log.read_text(), re.M)[1])
                      for key in ('echo','bulk'))
        assert (echo != bulk) == mode.endswith('2')
        assert Path(f'/proc/{server.pid}/task/{echo}/comm').read_text().strip() == 'rtEcho'+str(echo)
        cap = sp.Popen(['tcpdump','--immediate-mode','-s','128','-B','4096','-i','lo','-nn','-tt','-K','--time-stamp-precision=nano',
                        'tcp port 9002'], stdout=(d/'packets').open('w'), stderr=stats.open('w'))
        wait_for(stats, 'listening on', cap)
        monitor = observer(echo, off) if observer else switches(echo, off)
        with monitor as offset:
            if replay:
                client = replay(env)
            elif os.getenv('LAB_POLL') == '1':
                with (d/'poll').open('w') as stream:
                    client = sp.check_output(['bin/poll'], env=env, text=True, timeout=16, stderr=stream)
            else:
                client = sp.check_output(['bin/pressure'], env=env, text=True, timeout=16)
            wait_for(log, 'SAVED', server)
        if mode != 'idle':
            assert 'bytes read 32768000' in client and 'drained=2000' in log.read_text()
        time.sleep(.25)
    finally:
        if cap:
            cap.send_signal(signal.SIGINT)
            cap.wait(timeout=4)
        server.terminate()
        server.wait(timeout=4)
    assert re.search(r'^0 packets dropped', stats.read_text(), re.M)
    print('run', run_id, mode, re.search('n=.*', client)[0])
    report(d, echo, bulk, off, mode, run_id, output, offset)


def report(d, echo, bulk, off, mode, run_id, output, offset):
    ping = [list(map(int,l.split())) for l in (d/'client').read_text().splitlines()]
    reads, tasks = [], []
    for l in (d/'server').read_text().splitlines():
        k, *v = l.split()
        if k == 'echo':
            reads.append(int(v[0]))
        else:
            tasks.append((k, *map(int,v)))
    packets = []
    for l in (d/'packets').read_text().splitlines():
        if l.endswith('length 1'):
            packets.append((int(l.split()[0].replace('.','')), '.9002 >' in l))
    assert len(reads) == len(ping) == len(packets)//2 and len(packets)%2 == 0, (len(reads),len(ping),len(packets))
    names = ['active','setup','tick','alloc','write','tail','stats','print']
    if mode in ('Ccold','Cwarm'):
        names += ['schedule','format','output']
    samples = []
    ti = oi = 0
    warm = int(os.getenv('LAB_WARM', '300'))
    origin = ping[warm][0]
    with open(output, 'a') as f:
        for i in range(warm,len(ping)):
            a,b,rtt = ping[i]
            (req,x),(resp,y) = packets[2*i:2*i+2]
            h = reads[i]
            assert not x and y and a <= req <= h <= resp <= b and abs((b-a)-rtt) < 50000
            phases = [req-a,h-req,resp-h,b-resp]
            overlap = dict.fromkeys(names,0)
            while ti < len(tasks) and tasks[ti][2] <= req:
                ti += 1
            j = ti
            while j < len(tasks) and tasks[j][1] < h:
                k,s,e = tasks[j]
                overlap['stats' if k.startswith('stats') else k] += min(h,e)-max(req,s)
                j += 1
            while oi < len(off) and off[oi][1] <= req:
                oi += 1
            j = oi
            away = 0
            while j < len(off) and off[j][0] < h:
                s,e = off[j]
                away += min(h,e)-max(req,s)
                j += 1
            row = [run_id,mode,'split' if mode.endswith('2') else 'shared',i-warm+1,a-origin,rtt,
                   *phases,*overlap.values(),away]
            print(*row,sep=',',file=f)
            samples.append((rtt,i,a,b,phases,overlap,away))
    vm = [(int(l.split(']')[0][1:-2])+offset,l) for l in (d/'vm').read_text().splitlines()]
    assert vm[0][0] < origin < vm[0][0]+10**10
    if mode in ('Ccold','Cwarm'):
        for name in ('setup','schedule','format','output'):
            s,e = next((s,e) for k,s,e in tasks if k==name)
            ns = sum(max(0,min(e,b)-max(s,a)) for a,b in off)
            loads = sum(s<=t<=e and 'class,load' in l and int(l.split(']')[1][1:])==bulk for t,l in vm)
            print(name,'us',round((e-s)/1000,3),'off_us',round(ns/1000,3),'loads',loads)
        for _,i,a,b,phases,overlap,away in samples[:10]:
            if overlap['format'] or overlap['setup']:
                print('id',i-warm+1,'dispatch_us',phases[1]/1000,'setup_us',overlap['setup']/1000,
                      'format_us',overlap['format']/1000)
        return
    print('stats [tick,start_us,duration_us]',[(k[5:],(s-origin)//1000,(e-s)//1000)
          for k,s,e in tasks if k.startswith('stats') and s < ping[-1][1]])
    for k,s,e in tasks:
        if k == 'stats500':
            loads = [l for t,l in vm if s <= t <= e and 'class,load' in l and int(l.split(']')[1][1:]) == bulk]
            print('stats500 worker_loads',len(loads),'LambdaForm',sum('LambdaForm' in l for l in loads))
    print('id start_us rtt_us [tx dispatch echo rx]us bulk_overlap_us off_cpu_us')
    for rtt,i,a,b,phases,overlap,away in sorted(samples,reverse=True)[:2]:
        print(i-warm+1, (a-origin)//1000, round(rtt/1000,3), [round(x/1000,3) for x in phases],
              {k:round(v/1000,3) for k,v in overlap.items() if v}, round(away/1000,3))
        stamps = [l for t,l in vm if a <= t <= b]
        loads = [l for l in stamps if 'class,load' in l and int(l.split(']')[1][1:]) == echo]
        print('echo_worker_class_loads',len(loads), 'examples',
              [l.split(']')[-1].split()[0].split('/')[0] for l in loads[:3]])
    print('vm events [end_us,event]',[(int((t-origin)/1000),l.split(']')[-1].strip())
            for t,l in vm if ('Pause ' in l or 'safepoint' in l.split(']')[2])
            and origin <= t <= ping[-1][1]])


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as tmp:
        run(Path(tmp), *sys.argv[1:])
