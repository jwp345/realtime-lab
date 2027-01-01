"""Replay the 03-P binary sources without runtime/trace or runtime patches."""
import csv
import gzip
import shutil
import statistics
from bisect import bisect_left, bisect_right
import os
from pathlib import Path
import re
import subprocess as sp
import sys
import tempfile
from latency import run, anchor
from probes import ROOT


def launch(inst, binary):
    (inst/'trace_marker').write_text('client-start')
    data = (inst/'trace').read_text()
    pid = re.search(r'-(\d+)\s+.*client-start', data)[1]
    (inst/'set_event_pid').write_text(pid)
    (inst/'options/event-fork').write_text('1')
    if os.getenv('LAB_AH'):
        from getp import enable
        enable(inst,pid)
    for side in ('enter','exit'):
        event = inst/'events/raw_syscalls'/('sys_'+side)
        (event/'filter').write_text('id == 0 || id == 1 || id == 281')
        (event/'enable').write_text('1')
    os.execl(binary,binary)


def capture(env, binary, rows, instrument=None, sys_only=False):
    inst = ROOT/'instances'/('echo_replay'+str(os.getpid()))
    sched = ROOT/'instances'/('wake_replay'+str(os.getpid()))
    name = 'rtping'+str(os.getpid())
    exe = Path(env['LAB_TIMELINE'])/name
    shutil.copy(binary,exe)
    inst.mkdir()
    try:
        sched.mkdir()
        for src in (sched,inst):
            (src/'buffer_size_kb').write_text('8192')
        if os.getenv('LAB_AH'):
            (inst/'per_cpu/cpu10/buffer_size_kb').write_text('49152')
        (sched/'trace_clock').write_text('mono')
        for event, filt in [('sched_switch',f'prev_comm == "{name}" || next_comm == "{name}"'),
                            ('sched_wakeup',f'comm == "{name}"')]:
            folder = sched/'events/sched'/event
            (folder/'filter').write_text(filt)
            (folder/'enable').write_text('1')
        (inst/'trace_clock').write_text('mono')
        from contextlib import nullcontext
        with instrument(inst,exe) if instrument else nullcontext():
            before = anchor()
            result = sp.check_output([sys.executable,'-B',__file__,'launch',str(inst),str(exe)],
                                     env=env,text=True,timeout=16)
            (inst/'tracing_on').write_text('0')
            (sched/'tracing_on').write_text('0')
            after = anchor()
            primary = (inst/'trace').read_text()
        data = ''
        for src in (inst,sched):
            part = primary if src==inst else (src/'trace').read_text()
            a,b = re.search(r'entries-in-buffer/entries-written:\s*(\d+)/(\d+)',part).groups()
            print('entries',a,b,'drift',after-before)
            assert a==b and abs(after-before)<50000
            data += part
        for line in data.splitlines():
            if sys_only and 'sys_enter:' not in line and 'sys_exit:' not in line:
                continue
            m = re.search(r'-(\d+)\s+.*? (\d+)\.(\d+): (.*)',line)
            if m:
                t = int(m[2])*10**9+int(m[3].ljust(9,'0'))+(before+after)//2
                rows.append((t,int(m[1]),m[4]))
        return result
    finally:
        inst.rmdir()
        sched.rmdir()


def trial(case,dest):
    sp.run(['ip','link','set','lo','up'],check=True)
    rows = []
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        kind = case.split('-')[0]
        binary = 'bin/replay/'+('reuse' if kind=='reuse' else 'rtt')
        def client(env):
            if kind=='nogc':
                env['GOGC']='off'
            return capture(env,binary,rows)
        run(d,'idle' if kind=='idle' else 'D2',case,d/'data',replay=client)
        analyze(d,case,rows,dest)


def analyze(d,case,rows,dest):
    start = {}
    wakes, switch, polls, reads, writes = {},{},[],[],[]
    for t,p,s in rows:
        m = re.match(r'sys_enter: NR (\d+) \(([0-9a-f]+), [^,]+, ([0-9a-f]+),',s)
        if m:
            start[p] = t,int(m[1]),int(m[2],16),int(m[3],16)
        m = re.match(r'sys_exit: NR (\d+) = (-?\d+)',s)
        if m and p in start:
            a,n,fd,size = start.pop(p)
            if n!=int(m[1]):
                continue
            ret = int(m[2])
            if n==281 and ret>0:
                polls.append((t,a,p))
            elif n in (0,1) and size==1 and ret==1:
                (reads if n==0 else writes).append((t,a,p,fd))
        for key,pattern in [(wakes,r'sched_wakeup: comm=rtping\d+ pid=(\d+)'),
                            (switch,r'next_comm=rtping\d+ next_pid=(\d+)')]:
            m = re.search(pattern,s)
            if m:
                key.setdefault(int(m[1]),[]).append(t)
    print('calls',len(reads),len(writes),len(polls),'wakes',sum(map(len,wakes.values())))
    ping = [int(l.split()[0]) for l in (d/'client').read_text().splitlines()]
    assert len(reads)==len(ping) and wakes and switch
    fd, = {r[-1] for r in reads}
    writes = [r for r in writes if r[-1]==fd]
    assert len(writes)==len(reads)
    samples = []
    with open(dest,'a') as out:
        for r in csv.reader((d/'data').open()):
            i = int(r[3])
            n = i+299
            resp = ping[n]+sum(map(int,r[6:9]))
            rx = int(r[9])
            end,a,p,_ = reads[n]
            assert ping[n]-1000<=writes[n][0]<=a<=end<=resp+rx+1000
            hits = polls[bisect_left(polls,(resp-1000,)):bisect_left(polls,(a+1,))]
            extra = ['']*5
            if len(hits)==1:
                leave,enter,tid = hits[0]
                extra = [enter-resp,leave-resp,int(tid==p),'','']
                w = wakes.get(tid,[])
                j = bisect_right(w,leave)-1
                if j>=0 and w[j]>=max(enter,resp-1000):
                    x = switch.get(tid,[])
                    k = bisect_left(x,w[j])
                    if k<len(x) and x[k]<=leave:
                        extra[3:] = [w[j]-resp,x[k]-resp]
            row = [i,int(r[5]),rx,writes[n][0]-resp,a-resp,end-resp,resp+rx-end,len(hits),*extra]
            print(case,*row,sep=',',file=out)
            samples.append(row)
    print(case,'n',len(samples),'rx_median',statistics.median(r[2] for r in samples),
          'ge800',sum(r[2]>=800000 for r in samples),'matched_wake',sum(r[-1]!='' for r in samples))
    for r in sorted(samples,key=lambda r:-r[2])[:3]:
        print('peak',case,*r)


if __name__=='__main__':
    if sys.argv[1]=='launch':
        launch(Path(sys.argv[2]),sys.argv[3])
    elif len(sys.argv)==3:
        trial(*sys.argv[1:])
    else:
        with tempfile.TemporaryDirectory(dir='bin') as tmp:
            dest = Path(tmp)/'rows'
            dest.write_text('case,id,rtt,rx,write_exit,read_enter,read_exit,tail,polls,ep_enter,ep_exit,same_tid,wake,switch_in\n')
            for case in ['orig-1','reuse-1','idle-1','nogc-1','nogc-2','idle-2','reuse-2','orig-2','orig-3','idle-3','nogc-3','reuse-3']:
                for attempt in range(2):
                    result = Path(tmp)/case
                    result.write_text('')
                    ret = sp.run(['unshare','-n',sys.executable,'-B',__file__,case,str(result)])
                    if ret.returncode==0:
                        break
                    print('discard failed trace',case,attempt)
                ret.check_returncode()
                with dest.open('a') as f:
                    f.write(result.read_text())
                with gzip.open(sys.argv[1],'wb') as f:
                    f.write(dest.read_bytes())
