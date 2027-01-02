import math
import statistics as st
from pathlib import Path

arms = ['original','refresh']

def blocks(stage):
    for i in range(1,9):
        d=Path('results')/('03-'+stage.upper())/f'{stage}-{i}'
        assert (d/'sources.txt').read_text().split()[:2]==[
            '0705d4cb057c4998c9062b35a8b3e2193a486a6f','6c86936eb27142a8f6d81a495ac86a816cb37044']
        for p in [1,2]:
            order=arms if (i+p)%2==0 else arms[::-1]
            if stage!='bh':
                assert (d/'order.txt').read_text().splitlines()[2*p-2:2*p]==[f'{p} {a}' for a in order]
            yield d,p,order

def summarize(rows,pp=False):
    assert len(rows)==16
    print('metric original_median refresh_median estimate lo95 hi95 original_first refresh_first loo_min loo_max positive_pairs')
    for k in rows[0][0]:
        def diff(a,b):
            return 100*(b-a) if pp else math.log(b/a)
        inv=(lambda x:x) if pp else math.exp
        y=[diff(a[k],b[k]) for a,b,_ in rows]
        z=[st.mean(y[i:i+2]) for i in range(0,16,2)]
        m=st.mean(z)
        h=2.364624*st.stdev(z)/math.sqrt(8)
        by=[st.mean(x for x,r in zip(y,rows) if r[2]==arm) for arm in arms]
        loo=[st.mean(z[:i]+z[i+1:]) for i in range(8)]
        print(k,*(round(st.median(r[j][k] for r in rows),6) for j in (0,1)),
              *(round(inv(x),6) for x in [m,m-h,m+h,*by,min(loo),max(loo)]),sum(x>0 for x in y))
