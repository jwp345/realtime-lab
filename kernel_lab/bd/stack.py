import collections
import sys

run,tool=sys.argv[1:]
counts=collections.Counter()
examples={}
for line in open('cpu.txt'):
    if tool=='async':
        stack,weight=line.rstrip().rsplit(' ',1)
        kind='cpu'
        cl='-'
    else:
        kind,cl,weight,stack=line.split(' ',3)
        kind=kind.split('.')[-1]
    stack=stack.replace('/','.').strip()
    rec='DefaultResourceLeak.record0' in stack or 'DefaultResourceLeak::record0' in stack
    trace='ResourceLeakDetector$TraceRecord' in stack
    fill='fillInStackTrace' in stack or 'fill_in_stack_trace' in stack
    counts[kind,'all']+=int(weight)
    if rec:
        counts[kind,'record']+=int(weight)
        if trace: counts[kind,'trace']+=int(weight)
        if fill: counts[kind,'fill']+=int(weight)
        if 'compareAndSet' in stack: counts[kind,'cas']+=int(weight)
        if cl.endswith('$TraceRecord'): counts[kind,'node']+=int(weight)
        if fill or trace: examples[kind]=stack
assert counts
for kind in sorted(set(k for k,_ in counts)):
    print(run,kind,*(counts[kind,c] for c in ('all','record','trace','fill','cas','node')),sep=',')
for kind,stack in examples.items():
    with open('example-'+kind+'.txt','w') as f: print(stack,file=f)
