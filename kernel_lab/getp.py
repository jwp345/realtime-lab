"""03-AH. Use only with the exact 03-P replay image and CPU 10."""
from bisect import bisect_left, bisect_right
import csv
import hashlib
import os
import re
import sys
from pathlib import Path
from cpuplace import trial
from dispatch import instrument, report

# Instruction file offsets in the checked, non-PIE executable.
marks = [('clockin',0x51c28),('clockout',0x51c42),('lockin',0x51c94),('lockout',0x51ca5)]


def enable(inst,pid):
    for event in ('irq_vectors/local_timer','irq_vectors/call_function','irq_vectors/call_function_single',
                  'irq_vectors/reschedule','irq_vectors/irq_work','irq/softirq','irq/irq_handler',
                  'timer/hrtimer_expire'):
        for suffix in ('_entry','_exit'):
            (inst/'events'/(event+suffix)/'enable').write_text('1')
    for event in ('exceptions/page_fault_user','exceptions/page_fault_kernel','signal/signal_deliver',
                  'syscalls/sys_enter_futex','syscalls/sys_exit_futex','syscalls/sys_enter_sched_yield'):
        (inst/'events'/event/'enable').write_text('1')
    (inst/'set_ftrace_pid').write_text(pid)
    (inst/'options/function-fork').write_text('1')
    (inst/'set_ftrace_filter').write_text('uprobe_notify_resume arch_uprobe_pre_xol arch_uprobe_post_xol')
    (inst/'current_tracer').write_text('function')


def probes(inst,exe):
    assert hashlib.sha256(exe.read_bytes()).hexdigest()=='94e8aea54ca39cafa92d37fe28069887257b938462f9b8f56ce8b084a8906c8d'
    assert os.sched_getaffinity(0)=={10}
    return instrument(inst,exe,marks if 'split' in sys.argv[1] else [])


def detail(d,case,rows,dest):
    report(d,case,rows,dest)
    origin = int((d/'client').read_text().splitlines()[300].split()[0])
    data = list(csv.reader((d/'data').open()))
    rows.sort(key=lambda r:r[0])
    times = [r[0] for r in rows]
    expected = ['pollback1']+([k for k,v in marks] if 'split' in case else [])+['getp0']
    with open(dest+'.ah','w') as f:
        for r in csv.reader(open(dest+'.phases')):
            i,ep = int(r[1]),int(r[4])
            raw = data[i-1]
            t = origin+sum(map(int,raw[4:5]+raw[6:9]))+ep+sum(map(int,r[5:8]))
            gap = int(r[8])
            window = rows[bisect_left(times,t):bisect_right(times,t+gap)]
            pts = [(a,p,s.split(':')[0]) for a,p,s in window if s.split(':')[0] in expected]
            if [k for a,p,k in pts]!=expected or len({p for a,p,k in pts})!=1:
                continue
            pid = pts[0][1]
            assert pts[0][0]==t and pts[-1][0]==t+gap
            parts = [y[0]-x[0] for x,y in zip(pts,pts[1:])]
            events = []
            for a,p,s in window:
                key = s.split(':')[0].split()[0]
                if key=='sched_switch':
                    if 'prev_pid='+str(pid)+' ' in s:
                        key='out'
                    elif 'next_pid='+str(pid)+' ' in s:
                        key='in'
                    else:
                        continue
                elif p!=pid or key=='sched_wakeup':
                    continue
                if not re.fullmatch('[a-zA-Z_0-9]+',key):
                    continue
                events.append(str(a-t)+'/'+key)
            print(case,i,gap,'+'.join(map(str,parts)),' '.join(events),sep=',',file=f)


if __name__=='__main__':
    os.environ['LAB_AH']='1'
    case = sys.argv[1]
    assert case.startswith('quiet')
    trial(case,'bin/'+case+'.data',probes,detail)
