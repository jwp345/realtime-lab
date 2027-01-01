"""Check live JOL layouts and fork-level JMH observations. Run with Python 3."""
import json
import re
import sys
from pathlib import Path
from statistics import mean

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2]/'results'/'03-AM'
layout = (root/'layout.txt').read_text()
assert 'Instrumentation.getObjectSize matched all JOL sizes' in layout
for label, size in [('tracker',48),('entry',32),('start',48),('end',48),('chunk',48),
                    ('slot0[32]',80),('slot1[32]',144),('slot2[32]',144),('slot3[32]',272)]:
    found = re.findall('^'+re.escape(label)+r' \S+ (\d+)$', layout, re.M)
    assert found and set(map(int,found)) == {size}, (label, found)

def chunks(depth):
    return (depth+31)//32

def expected(start, end):
    return 48+32+2*48+688*(chunks(start)+chunks(end))

assert re.findall(r'^total=(\d+)', layout, re.M) == ['1552','2928','7056']
def alloc(row, iters):
    m, = [v for k,v in row['secondaryMetrics'].items() if k.endswith('gc.alloc.rate.norm')]
    assert m['scoreUnit']=='B/op' and row['forks']==2
    assert [len(f) for f in m['rawData']]==[iters]*2
    assert abs(mean(map(mean,m['rawData']))-m['score']) < 1e-6
    return m

replay = json.loads((root/'replay.json').read_text())
row, = [r for r in replay if r['params']['level']=='PARANOID']
assert abs(alloc(row,6)['score']-1552)<1
print('case,target,extra,start,end,expected_B,observed_B,error_B,ns_per_op,error_ns')
for case in ('depth','nostack'):
    lines = (root/(case+'-depths.txt')).read_text().splitlines()
    rows = json.loads((root/(case+'.json')).read_text())
    targets = {0} if case=='nostack' else {0,31,32,33,34,63,64,65,66,96,97,98,128,129,130}
    assert len(rows)==len(targets) and len(lines)==2*len(rows)
    for r in sorted(rows,key=lambda x:int(x['params']['target'])):
        target = int(r['params']['target'])
        targets.remove(target)
        pair = [s for s in lines if s.startswith(f'DEPTH target={target} ')]
        assert len(pair)==2 and pair[0]==pair[1]
        _,extra,start,end = map(int,re.findall(r'\d+',pair[0]))
        if case=='nostack':
            assert '-XX:-StackTraceInThrowable' in r['jvmArgs'] and start==end==0
        else:
            assert (not target or target==start) and start==end+1
        m = alloc(r,5)
        p = r['primaryMetric']
        assert p['scoreUnit']=='ns/op'
        b = expected(start,end)
        assert all(abs(mean(f)-b)<0.05 for f in m['rawData']), (target,m['score'],b)
        print(f"{case},{target},{extra},{start},{end},{b},{m['score']:.3f},{m['scoreError']:.3f},{p['score']:.2f},{p['scoreError']:.2f}")
