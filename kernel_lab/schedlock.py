"""03-AE. Separate a busy lock from elapsed time around lock2."""
import csv
import gzip
import re
import statistics
import subprocess as sp
import sys
import tempfile
from pathlib import Path
from cpuplace import trial
from dispatch import instrument


def probes(inst,exe,verify=False):
    # Verify the exact amd64 instruction sequence of the replay build.
    def check(fn,items):
        asm = sp.check_output(['objdump','-d','--disassemble='+fn,exe],text=True)
        for address,part in items.items():
            assert re.search(r'^\s*'+address+r':.*'+re.escape(part),asm,re.M),address
    check('runtime.findRunnable',{'451c17':'<runtime.netpoll>', '451c1c':'mov',
        '451c30':'<runtime.nanotime1.abi0>','451c35':'xorps','451ca0':'<runtime.lock2>',
        '451ca5':'mov','451cad':'<runtime.pidleget>'})
    check('runtime.lock2',{'41aa76':'xchg','41aa78':'$0x1,%cl','41aa7b':'41aac2','41aa7d':'mov'})
    seg, = [s for s in map(str.split,sp.check_output(['readelf','-lW',exe],text=True).splitlines())
            if s and s[0]=='LOAD' and int(s[2],16)<=0x41aa76 and int(s[2],16)+int(s[4],16)>0x451cad]
    delta = int(seg[1],16)-int(seg[2],16)
    extra = [('fast',0x41aac2+delta)] if verify else []
    return instrument(inst,exe,extra+[(k,addr+delta) for k,addr in
        [('clockend',0x451c35),('lockcall',0x451ca0),('lockret',0x451ca5),('busy',0x41aa7d)]])


def report(d,case,rows,dest):
    spans = []
    fast = set()
    active = {}
    for t,p,s in rows:
        key = s.split(':')[0]
        if key=='pollback1':
            active[p] = [t]
        elif p in active:
            v = active[p]
            if key=='busy' and len(v)==3:
                v.append('busy')
            elif key=='fast' and len(v)==3:
                fast.add((p,v[0]))
            elif key in ('clockend','lockcall','lockret','getp0'):
                expected = ['clockend','lockcall','lockret','getp0']
                count = len(v)-1-int('busy' in v)
                assert key==expected[count],(key,v)
                v.append(t)
                if key=='getp0':
                    if case.endswith('verify'):
                        assert ((p,v[0]) in fast) != ('busy' in v)
                    spans.append((v[0],v[-1],int('busy' in v),[x for x in v if x!='busy']))
                    del active[p]
    assert spans
    print('fast probe',len(fast) if case.endswith('verify') else 'disabled')
    origin = int((d/'client').read_text().splitlines()[300].split()[0])
    data = list(csv.reader((d/'data').open()))
    from bisect import bisect_left
    spans.sort()
    matched = []
    with open(dest+'.locks','w') as f:
        for raw,r in zip(data,csv.reader(open(dest))):
            if r[11]!='1':
                continue
            resp = origin+sum(map(int,raw[4:5]+raw[6:9]))
            a,b = resp+int(r[10]),resp+int(r[5])
            candidates = [v for v in spans[bisect_left(spans,(a,)):bisect_left(spans,(b+1,))] if v[1]<=b]
            if len(candidates)!=1:
                continue
            start,end,busy,marks = candidates[0]
            stamps = [a,*marks,b]
            diffs = [y-x for x,y in zip(stamps,stamps[1:])]
            assert sum(diffs)==b-a
            row = [int(r[1]),int(r[3]),b-a,busy,*diffs]
            matched.append(row)
            print(case,*row,sep=',',file=f)
    print('scope',case,'calls',len(spans),'busy',sum(s[2] for s in spans),
          'linked',len(matched),'busy_linked',sum(r[3] for r in matched))
    print('gap_max',max(matched,key=lambda r:r[2]),'lock_max',max(matched,key=lambda r:r[7]))
    print('median', [statistics.median(col) for col in list(zip(*matched))[1:]])


if __name__=='__main__':
    if len(sys.argv)==3:
        trial(sys.argv[1],sys.argv[2],lambda i,e:probes(i,e,sys.argv[1].endswith('verify')),report)
    else:
        with tempfile.TemporaryDirectory() as tmp, gzip.open(sys.argv[1],'wt') as out:
            print('case,id,rx,gap,busy,to_pollback,through_clock,to_lock,lock,to_getp,to_read',file=out)
            for case in ['same81','apart82','same83','same84']:
                dest = str(Path(tmp)/case)
                sp.run(['unshare','-n',sys.executable,'-B',__file__,case,dest],check=True)
                out.write(Path(dest+'.locks').read_text())
