"""Validate every CAS, candidate position, draw, and all 32 report decisions."""
import csv
import gzip
from collections import Counter, defaultdict
from pathlib import Path
from recover import decode

base=Path("results/03-BF")
source=Path("results/03-BE/be-logs-4")
arms=['original','refresh']
old={a:decode(source/(a+'-quality.log.gz')) for a in arms}
groups=defaultdict(Counter)


def trace(path,cases,plan):
    by_case=defaultdict(dict)
    with gzip.open(path,'rt') as f:
        for line in csv.DictReader(f):
            i,op,n,bound,raw,used,ok,size,seq=map(int,line.values())
            assert seq not in by_case[i]
            assert bool(seq)==bool(ok)
            if n<4:
                assert (bound,raw,used)==(0,-1,-1)
            else:
                assert bound==1<<min(n-4,30) and 0<=raw<bound and 0<=used<bound
            if not plan: assert raw==used
            assert size==n+int(used<=0)
            by_case[i][seq]=(op,n,used)
    assert set(by_case)==set(cases)
    failures=0
    for i,rows in by_case.items():
        assert set(rows)-{0}==set(range(1,37))
        n=1
        draws=[]
        for seq in range(1,37):
            op,depth,used=rows[seq]
            assert depth==n
            if seq in (3,4):
                assert {rows[3][0],rows[4][0]}=={3,4}
            else:
                assert op==seq
            if seq>=5: draws.append(str(int(used!=0)))
            n+=int(used<=0)
        if 0 in rows:
            assert rows[0]==(rows[4][0],3,-1)
            failures+=1
        order='O' if rows[3][0]==3 else 'R'
        assert (order,''.join(draws),int(order=='O' or rows[5][2]==0))==cases[i]
        if plan:
            assert cases[i]==old[plan][i] and 0 in rows
    return failures


def stats(cases):
    assert set(cases)==set(range(512))
    c=Counter(a+b[0] for a,b,keep in cases.values())
    c['owner']=sum(keep for a,b,keep in cases.values())
    assert c['owner']==512-c['R1']
    c['first']=c['O0']+c['O1']
    c['draw1']=c['O1']+c['R1']
    c['n']=len(cases)
    return c


def show(label,c):
    print(label,*(c[k] for k in ['n','O0','O1','R0','R1','first','draw1','owner']),
          c.get('failed',''),sep=',')


print('label,n,O0,O1,R0,R1,owner_first,draw1,owner_kept,failed_CAS')
for arm in arms:
    show('BE-'+arm,stats(old[arm]))
for job in ['replay','one','two','three','four']:
    folder=base/('bf-'+job)
    logs=sorted(folder.glob('*.log.gz'))
    assert len(logs)==(4 if job=='replay' else 8)
    for log in logs:
        name=log.name.split('.')[0]
        cases=decode(log)
        c=stats(cases)
        plan=name.split('-')[0] if job=='replay' else None
        if not name.startswith('plain'):
            c['failed']=trace(folder/(name+'.csv.gz'),cases,plan)
        show(job+'-'+name,c)
        if not plan:
            mode,rep,arm=name.split('-')
            groups[mode+'-'+arm].update(c)
for label,c in sorted(groups.items()):
    assert c['n']==4096
    show('total-'+label,c)
assert len(groups)==4
