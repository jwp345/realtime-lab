"""03-Y. Isolated tracefs instance for the echo Worker."""
from contextlib import contextmanager
from pathlib import Path
import os
import re
import subprocess as sp
import tempfile
import sys
import csv
import statistics
from latency import run, anchor
from probes import ROOT


class Worker:
    def __init__(self):
        self.group = 'labworker'+str(os.getpid())
        self.inst = ROOT/'instances'/self.group
        self.enabled = []
        self.probes = []
        self.rows = []

    def enable(self, event, filt):
        p = self.inst/'events'/event
        (p/'filter').write_text(filt)
        (p/'enable').write_text('1')
        self.enabled.append(p)

    def probe(self, kind, name, target, system='uprobe_events'):
        with os.fdopen(os.open(ROOT/system,os.O_WRONLY|os.O_APPEND),'w') as f:
            f.write(f'{kind}:{self.group}/{name} {target}\n')
        self.probes.append((system,name))
        self.enable(self.group+'/'+name, f'common_pid == {self.pid}')

    def __enter__(self):
        self.inst.mkdir()
        try:
            (self.inst/'trace_clock').write_text('mono')
            self.enable('sched/sched_switch','prev_comm ~ "rtEcho*" || next_comm ~ "rtEcho*"')
            return self
        except BaseException:
            self.__exit__()
            raise

    def __exit__(self,*args):
        for p in self.enabled:
            (p/'enable').write_text('0')
        self.inst.rmdir()
        for system,name in self.probes:
            with os.fdopen(os.open(ROOT/system,os.O_WRONLY|os.O_APPEND),'w') as f:
                f.write(f'-:{self.group}/{name}\n')

    def setup(self, name):
        self.enable('sched/sched_stat_runtime', f'comm == "{name}"')
        if self.case.startswith('light'):
            return
        for side in ['enter','exit']:
            self.enable('syscalls/sys_'+side+'_futex', f'common_pid == {self.pid}')
        lib = Path(sp.check_output(['which','java'],text=True).strip()).resolve().parents[1]/'lib/server/libjvm.so'
        syms = sp.check_output(['nm',str(lib)],text=True).splitlines()
        loads = sp.check_output(['readelf','-lW',str(lib)],text=True).splitlines()
        for key,part in [('policy','CompilationPolicy23method_invocation_event'),
                         ('broker','CompileBroker14compile_method'),('contend','Mutex14lock_contended')]:
            addr, = [int(l.split()[0],16) for l in syms if part in l and 'DirectiveSet' not in l]
            off, = [addr-int(s[2],16)+int(s[1],16) for s in map(str.split,loads)
                    if s and s[0]=='LOAD' and int(s[2],16)<=addr<int(s[2],16)+int(s[4],16)]
            for k in 'pr':
                self.probe(k,key+k,f'{lib}:0x{off:x}')

    @contextmanager
    def observe(self, tid, off):
        name = 'rtEcho'+str(tid)
        trace = self.inst/'trace'
        pre = trace.read_text()
        ids = set(re.findall(r'prev_comm='+name+r' prev_pid=(\d+)',pre))
        assert len(ids)==1, pre[-400:]
        self.pid = int(ids.pop())
        (self.inst/'tracing_on').write_text('0')
        self.setup(name)
        trace.write_text('')
        offset = anchor()
        (self.inst/'tracing_on').write_text('1')
        yield offset
        (self.inst/'tracing_on').write_text('0')
        drift = anchor()-offset
        data = trace.read_text()
        a,b = re.search(r'entries-in-buffer/entries-written:\s*(\d+)/(\d+)',data).groups()
        assert a==b and abs(drift)<50000
        print('entries',a,'drift_ns',drift)
        out = None
        for l in data.splitlines():
            m = re.search(r'(\d+)\.(\d+): (\w+)(?:: |\(| -> )(.*)',l)
            if not m:
                continue
            t = int(m[1])*10**9+int(m[2].ljust(9,'0'))+offset
            if m[3]=='sched_switch':
                if 'prev_comm='+name+' ' in m[4]:
                    out = t
                elif out and 'next_comm='+name+' ' in m[4]:
                    off.append((out,t))
                    out = None
            key = m[3]
            if key=='sys_futex':
                key = 'sys_enter_futex' if 'sys_futex(' in l else 'sys_exit_futex'
            self.rows.append((t,key,m[4]))
        assert len(self.rows)==int(a), (len(self.rows),a)
        assert off


def trial(case):
    os.environ['LAB_CPU_SLICES'] = '1'
    sp.run(['ip','link','set','lo','up'],check=True)
    with tempfile.TemporaryDirectory() as tmp, Worker() as w:
        d = Path(tmp)
        w.case = case
        opts = ['-XX:Tier3LoadFeedback=100000'] if 'flat' in case else []
        run(d,'idle',case,d/'data',opts,observer=w.observe)
        analyze(w.rows,d,case)


def analyze(rows,d,case):
    spans = {}
    for name in ['policy','broker','contend']:
        stack = []
        spans[name] = []
        for t,k,v in rows:
            if k==name+'p':
                stack.append(t)
            elif k==name+'r':
                start = stack.pop()
                if not stack:
                    spans[name].append((start,t))
        assert not stack
    if not case.startswith('light'):
        assert spans['policy'] and spans['broker']
    print('whole trace counts', {k:len(v) for k,v in spans.items()},
          'futex_entries',sum(k=='sys_enter_futex' for t,k,v in rows))
    ping = [int(l.split()[0]) for l in (d/'client').read_text().splitlines()]
    data = list(csv.reader((d/'data').open()))
    print('count rtt_ns req_to_resp_ns full_slice_cpu_ns slice_wall_ns off_between_ns',
          'policy_n_ns broker_n_ns contend_n_ns futex_n wait_n wake_n')
    samples = []
    switches = [(t,'next_comm=rtEcho' in v) for t,k,v in rows if k=='sched_switch']
    for n in range(492,533):
        r = data[n-301]
        req = ping[n-1]+int(r[6])
        resp = req+int(r[7])+int(r[8])
        # Account complete Worker slices only, including the return to sleep.
        a = max(t for t,incoming in switches if t<=req)
        b = next(t for t,incoming in switches if t>=resp and not incoming)
        seq = [(t,i) for t,i in switches if a<=t<=b]
        if not seq[0][1]:
            seq = seq[1:]
        if not seq or seq[0][0]<req or b>=ping[n]:
            print('skip partial/shared',n)
            continue
        assert all(i==(j%2==0) for j,(t,i) in enumerate(seq))
        start = seq[0][0]
        wall = sum(y[0]-x[0] for x,y in zip(seq[::2],seq[1::2]))
        cpu = sum(int(re.search(r'runtime=(\d+)',v)[1]) for t,k,v in rows
                  if start<=t<=b and k=='sched_stat_runtime')
        assert cpu>0
        stats = []
        for pairs in spans.values():
            durations = [min(resp,e)-max(req,s) for s,e in pairs if s<resp and e>req]
            stats.extend([len(durations),sum(durations)])
        ops = [int(re.search(r'op: (?:0x)?([0-9a-f]+)',v)[1],16)&127
               for t,k,v in rows if req<=t<=resp and k=='sys_enter_futex']
        values = [int(r[5]),resp-req,cpu,wall,b-start-wall,*stats,len(ops),
                  ops.count(0)+ops.count(9),ops.count(1)+ops.count(10)]
        samples.append(values)
        print(case,n,*values)
    print(case,'median',len(samples),*[statistics.median(c) for c in zip(*samples)])


if __name__=='__main__':
    if len(sys.argv)>1:
        trial(sys.argv[1])
    else:
        for case in ['light','base1','flat1','flat2','base2','lightflat']:
            sp.run(['unshare','-n',sys.executable,'-B',__file__,case],check=True)
