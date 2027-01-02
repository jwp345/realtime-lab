"""Check the complete matrix. Performance medians exclude all audit runs."""
import csv
from pathlib import Path
from statistics import median

root=Path('results/03-BE')
print('clients,alloc,mode,arm,deliveries_sec,cpu_us,bytes,gc_count,gc_ms,p50_ms,p99_ms,p999_ms,tick99_ms,calls,published,failures,hit,max,loss_pct')
for clients in [100,1000]:
    for alloc in ['unpooled','pooled']:
        path=root/f'be-{alloc}-{clients}'
        for mode in ['hit','miss','audit']:
            trials=6 if mode=='hit' else 3
            data=list(csv.reader((path/(mode+'.csv')).open()))
            assert len(data)==3*trials
            for arm in ['original','refresh','drop']:
                rows=[r for r in data if r[1]==arm]
                assert [int(r[0]) for r in rows]==list(range(1,trials+1))
                samples=[]
                sums=[0]*5
                for r in rows:
                    assert r[2:5]==['advanced',alloc,'miss' if mode=='miss' else 'hit']
                    m,n,keys,hits,wall,cpu,b,gc,ms,p50,p99,p999,tick99,tmax=map(int,r[5:19])
                    assert m==clients and keys==1 and hits==(0 if mode=='miss' else n)
                    assert p50<=p99<=p999<=tmax and len(r)==(24 if mode=='audit' else 19)
                    size=m*n
                    samples.append([size*1e9/wall,cpu/size/1000,b/size,gc,ms,
                                    p50/1e6,p99/1e6,p999/1e6,tick99/1e6])
                    if mode=='audit':
                        calls,pub,f,h,mx=map(int,r[19:])
                        assert calls==n*((7 if alloc=='unpooled' else 8)*m+2)
                        assert calls>=h and f>=max(h,mx)
                        if arm=='drop':
                            assert pub+f==calls and f==h and mx==1
                        else:
                            assert calls==pub
                        sums=[a+b for a,b in zip(sums[:4],[calls,pub,f,h])]+[max(sums[4],mx)]
                tail=sums+[round(100*(1-sums[1]/sums[0]),3)] if mode=='audit' else ['']*6
                print(clients,alloc,mode,arm,*(round(median(col),3) for col in zip(*samples)),*tail,sep=',')
