import csv,sys
from collections import Counter
from paired import blocks,arms,summarize
sys.path.insert(0,'kernel_lab/bf')
from recover import decode

rows=[]
counts=Counter()
for d,p,order in blocks('bg'):
    pair=[]
    schedules=[]
    for arm in arms:
        name=d/f'{p}-{arm}'
        data=decode(name.with_suffix('.log.gz'))
        with name.with_suffix('.csv').open() as f:
            events=list(csv.reader(f))
        assert set(data)==set(range(2048)) and len(events)==2048
        assert [int(e[0]) for e in events]==list(range(2048))
        schedules.append([e[1] for e in events])
        stats={}
        for group in ['all','O','R']:
            cases=[]
            for i,sub,last in events:
                if group!='all' and sub!=group: continue
                first,bits,kept=data[int(i)]
                assert last in ('O','R') and kept==(first=='O' or bits[0]=='0')
                cases.append([kept,first=='O',last=='O',last==first,first=='R' and bits[0]=='0'])
            assert len(cases)==(2048 if group=='all' else 1024)
            for k,col in zip(['kept','O_first','O_last','last_wins','R_first_O_survives'],zip(*cases)):
                stats[group+'_'+k]=sum(col)/len(col)
                counts[group,arm,k]+=sum(col)
        pair.append(stats)
    assert schedules[0]==schedules[1]
    rows.append((*pair,order[0]))
    print(d.name,p,order[0],*[int(a['all_kept']*2048) for a in pair])
for key in sorted(counts): print(*key,counts[key])
summarize(rows,True)
