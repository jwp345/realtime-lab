import gzip,sys,struct
sys.path.insert(0,'kernel_lab/bg')
from paired import blocks,arms,summarize

def q(v,k):
    return sorted(v)[(len(v)*k-1)//1000]/1e6

rows=[]
for d,p,order in blocks('bi'):
    pair=[]
    checks=(d/'checks.txt').read_text().splitlines()
    assert len(checks)==4
    for arm in arms:
        file=f'{p}-{arm}.gz'
        assert f'{file} verified 250000 writes' in checks
        ticks=list(struct.iter_unpack('>101q',gzip.open(d/file,'rb').read()))
        assert len(ticks)==2500
        assert all(0<=r[0]<=min(r[1:]) for r in ticks)
        assert all(b[j]+4000000>=a[j] for a,b in zip(ticks,ticks[1:]) for j in range(101))
        ticks=ticks[500:]
        lag=[r[0] for r in ticks]
        total=[t for r in ticks for t in r[1:]]
        actual=[t-r[0] for r in ticks for t in r[1:]]
        last=[max(r[1:]) for r in ticks]
        stats=dict(p999=q(total,999),p99=q(total,990),p50=q(total,500),
                   early999=q(total[:100000],999),late999=q(total[100000:],999),
                   after_send_start999=q(actual,999),lag999=q(lag,999),last99=q(last,990),
                   last999=q(last,999),maximum=max(last)/1e6)
        pair.append(stats)
        cutoff=sorted(total)[-200]
        print(d.name,p,arm,'p999_ms',stats['p999'],'lag_ge_step',sum(t>=4000000 for t in lag),
              'rounds_in_top200_incl_ties',sum(t>=cutoff for t in last))
    rows.append((*pair,order[0]))
summarize(rows)
