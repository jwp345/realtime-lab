"""Reconcile JFR allocation sites with ThreadMXBean deltas for the saved Ubuntu run."""
from collections import Counter
from pathlib import Path
import re

root=Path(__file__).resolve().parents[2]/'results'/'03-AO'
def read(name):
    src=(root/(name+'.txt')).read_text()
    events={}
    sites={}
    for s in src.splitlines():
        if s.startswith('close='):
            n,mx,pred,jfr,ns=map(int,re.findall(r'\d+',s))
            events[n]=(mx,pred,jfr)
            sites[n]=Counter()
    for s in src.splitlines():
        if ' x ' in s:
            k,_,n,b,cls,stack=s.split(' ',5)
            sites[int(n)][int(b),cls,stack]+=int(k)
    for n,(mx,pred,jfr) in events.items():
        assert sum(k*b for (b,c,s),k in sites[n].items())==jfr
        if name in ('full','raw','intern'): assert mx==jfr
    assert events[1001][:2]==(736,736) and events[1002][:2]==(1424,1424)
    if name in ('exclude','preload'):
        assert len(events)==2
        return
    n,=[n for n in events if n not in (1001,1002)]
    mx,pred,_=events[n]
    assert mx-pred==(6224 if name=='intern' else 6304)
    if name!='raw':
        assert str(n)+' load io.netty.util.ResourceLeakDetector$1' in src
        assert '(ZLio/netty/util/ResourceLeakDetector$1;)V level=4' in src
    if name=='normal': return
    extra=sites[n].copy()
    for key in list(extra):
        b,c,stack=key
        if c.endswith('$TraceRecord') or stack.startswith('java.lang.Throwable.fillInStackTrace:'):
            del extra[key]
    assert sum(b*k for (b,c,s),k in extra.items())==mx-pred
    return extra

for mode in ('normal','preload','exclude'): read(mode)
full=read('full')
assert full==read('raw')
intern=read('intern')
assert not (intern-full)
diff=full-intern
assert sorted((b,c) for b,c,s in diff)==[(24,'java.lang.String'),(56,'[B')]
assert all(s.startswith('java.lang.Class.initClassName') for b,c,s in diff)
classes=Counter()
sizes=Counter()
for (b,c,s),k in full.items():
    classes[c]+=k
    sizes[c]+=k*b
print('class,count,bytes')
for c in sorted(classes,key=lambda c:-sizes[c]): print(c,classes[c],sizes[c],sep=',')
print('total',sum(classes.values()),sum(sizes.values()),sep=',')
