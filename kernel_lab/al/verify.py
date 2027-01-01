"""Summarize JMH JSON without treating individual operations as independent runs."""
import json
from math import isclose, isfinite
from pathlib import Path
from statistics import mean

root = Path(__file__).resolve().parents[2]/'results'/'03-AL'
records = {}
for arm in ('original','candidate','close-true','close-false'):
    items = json.loads((root/(arm+'.json')).read_text(encoding='utf8'))
    assert len(items)=={'original':1,'candidate':4}.get(arm,3)
    for r in items:
        method = r['benchmark'].split('.')[-1]
        level = r.get('params',{}).get('level','baseline')
        assert method==('open' if level=='baseline' else 'trackAndClose')
        key = (arm,level)
        assert key not in records
        assert r['mode']=='thrpt' and r['threads']==1 and r['forks']==3
        assert r['warmupIterations']==4 and r['measurementIterations']==6
        assert r['warmupTime']==r['measurementTime']=='500 ms'
        assert r['jmhVersion']=='1.36'
        assert '-Dio.netty.leakDetection.level=disabled' in r['jvmArgs']
        assert '-Djmh.executor=CUSTOM' in r['jvmArgs']
        flags = [arg.split('=')[1] for arg in r['jvmArgs'] if arg.startswith('-Dio.netty.leakDetection.trackClose=')]
        assert flags==([arm.split('-')[1]] if arm.startswith('close-') else [])
        metrics = {'ops':r['primaryMetric']}
        for name in ('gc.alloc.rate.norm','gc.alloc.rate','gc.count'):
            metrics[name], = [v for k,v in r['secondaryMetrics'].items() if k.endswith(name)]
        assert metrics['ops']['scoreUnit']=='ops/s'
        assert metrics['gc.alloc.rate.norm']['scoreUnit']=='B/op'
        for name,metric in metrics.items():
            raw = metric['rawData']
            assert len(raw)==3 and all(len(row)==6 for row in raw)
            values = sum(raw,[])
            assert all(isfinite(x) and x>=0 for x in values)
            expected = sum(values) if name=='gc.count' else mean(values)
            assert isclose(metric['score'],expected,rel_tol=1e-6,abs_tol=1e-8)
        records[key] = metrics

print('arm,level,Mops_per_s,error_Mops_per_s,B_per_op,error_B_per_op,MB_per_s,GC_count,fork1_Mops,fork2_Mops,fork3_Mops')
for (arm,level),m in records.items():
    ops,alloc,rate,gc = m.values()
    print(arm,level,*(format(x,'.10g') for x in [ops['score']/1e6,ops['scoreError']/1e6,
          alloc['score'],alloc['scoreError'],rate['score'],gc['score'],
          *[mean(f)/1e6 for f in ops['rawData']]]),sep=',')
assert {l for a,l in records if a=='candidate'}=={'baseline','DISABLED','SIMPLE','PARANOID'}
for arm in ('close-true','close-false'):
    assert {l for a,l in records if a==arm}=={'DISABLED','SIMPLE','PARANOID'}
