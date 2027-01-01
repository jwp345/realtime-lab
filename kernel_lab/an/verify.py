"""Verify the fixed echo workload and emit averages across two independent JVMs."""
import csv
from pathlib import Path
import sys
from statistics import mean

root = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[2]/'results'/'03-AN'
counts = [0,1,2,3,4,5,6,7,8,12,16,24,32]
data = {}
for mode in ('probe','alloc-on','alloc-off','plain-on','plain-off','record','plain-zero'):
    for fork in (1,2):
        with (root/f'{fork}-{mode}.csv').open() as f:
            for name,t,n,k,*raw in csv.reader(f):
                key = (mode,t,int(n),int(k),fork)
                assert name==mode and key not in data
                values = list(map(int,raw))
                requests,total,num,cap,alloc,d,e,track,close,mixed,wrong,*record = values
                assert requests==2000 and total>0 and not mixed
                if mode.startswith('plain'):
                    assert k=='0' and num==0
                else:
                    assert k in ('0','1') and num==requests
                    assert cap==num*(256 if k=='0' else 1)
                if mode in ('probe','record'):
                    assert d and e
                    if not wrong:
                        assert track==num*(128+688*((d+31)//32))
                        assert close==num*(48+688*((e+31)//32))
                data[key] = values
assert len(data)==26*2*(2*4+3)
print('transport,H,in_start,in_end,out_start,out_end,in_model,out_model,in_measured,out_measured,probe_misses,record_misses,alloc_in_on,alloc_out_on,alloc_in_off,alloc_out_off,records,record_B,record_stack_B,hints,worker_on,worker_zero,worker_off,on_minus_zero_minus_records')
for t in ('nio','epoll'):
    for n in counts:
        def rows(m,k=0):
            return [data[m,t,n,k,f] for f in (1,2)]
        def avg(m,col,k=0):
            return mean(r[col]/r[0] for r in rows(m,k))
        ds=[]
        model=[]
        costs=[]
        for k in (0,1):
            (d,e),={(r[5],r[6]) for m in ('probe','record') for r in rows(m,k)}
            s0,e0 = ((22,22),(23,34))[k] if t=='nio' else ((21,20),(21,35))[k]
            assert (d,e)==(s0+2*k*n,e0+2*n)
            ds.extend([d,e])
            b=176+688*((d+31)//32+(e+31)//32)
            model.append(b)
            costs.append(avg('probe',7,k)+avg('probe',8,k))
            for m in ('probe','record'):
                assert sum(r[10] for r in rows(m,k)) < 40
        misses=[sum(r[10] for k in (0,1) for r in rows(m,k)) for m in ('probe','record')]
        alloc=[avg(m,4,k) for m in ('alloc-on','alloc-off') for k in (0,1)]
        rs=[avg('record',col) for col in range(11,15)]
        assert rs[0]==n+(10 if t=='nio' else 7) and rs[3]==n+2
        assert rs[1]>=rs[2]
        on,zero,off=[avg('plain-'+m,1) for m in ('on','zero','off')]
        print(','.join(map(str,[t,n,*ds,*model,*[round(v,3) for v in (*costs,*misses,*alloc,*rs,on,zero,off,on-zero-rs[1])]])))

for fork in (1,2):
    for control in ('base','swap','warm','c1','int','sync'):
        file=root/f'{fork}-order-{control}.csv'
        with file.open() as f:
            lines=list(csv.reader(f))
        assert len(lines)==6 and all(r[4]==r[6]=='2000' and r[13]=='0' for r in lines)
        assert [int(r[2]) for r in lines[::2]]==([1,0,2] if control=='swap' else [0,1,2])
        if control in ('warm','int','c1'):
            assert sum(int(r[14]) for r in lines)==0
