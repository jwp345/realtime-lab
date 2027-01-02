import csv,sys
sys.path.insert(0,'kernel_lab/bg')
from paired import blocks,arms,summarize

cells={}
for cell in ['hit192','hit48','miss192']:
    rows=[]
    steal=[]
    for d,p,order in blocks('bh'):
        with (d/(cell+'.csv')).open() as f:
            data=list(csv.reader(f))
        assert len(data)==4
        pair=data[2*p-2:2*p]
        assert [r[1] for r in pair]==order
        stats={}
        for r in pair:
            assert r[0]==str(p) and r[2:9]==['advanced','pooled',cell.rstrip('0123456789'),'1000','160','1',
                                            '0' if cell=='miss192' else '160']
            proc=[s.split() for s in (d/'cpu.txt').read_text().splitlines()
                  if s.split()[:3]==[str(p),cell,r[1]]]
            a,b=proc
            assert a[3:5]==b[3:5]==['4','cpu']
            steal.append(int(b[12])-int(a[12]))
            stats[r[1]]=dict(rate=160000e9/int(r[9]),cpu_ms=int(r[10])/1e6,
                             bytes_per_send=int(r[11])/160000,p999_ms=int(r[16])/1e6)
        rows.append((*[stats[a] for a in arms],order[0]))
        print(cell,d.name,p,order[0],*[round(stats[a]['rate']) for a in arms])
    print(cell,'steal ticks min/max',min(steal),max(steal))
    summarize(rows)
    cells[cell]=rows
    for arm in arms:
        allrows=[]
        for d,p,order in blocks('bh'):
            with (d/(cell+'.csv')).open() as f:
                allrows.extend(r for r in csv.reader(f) if r[:2]==[str(p),arm])
        print(cell,arm,'gc count and ms',*[sum(int(r[k]) for r in allrows) for k in [12,13]])

for other in ['hit48','miss192']:
    ratios=[]
    for x,y in zip(cells['hit192'],cells[other]):
        assert x[2]==y[2]
        ratios.append((*[{other:x[j]['rate']/y[j]['rate']} for j in (0,1)],x[2]))
    print('hit192 relative to',other)
    summarize(ratios)
