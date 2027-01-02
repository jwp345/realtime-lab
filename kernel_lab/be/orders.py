from pathlib import Path
import gzip
import re
print('order,arm,messages,owner,normal,both,neither')
for order in ['early','late','retry']:
    for arm in ['original','refresh','drop']:
        raw=gzip.open(Path('results/03-BE')/('be-order-'+order)/(arm+'-order.log.gz'),'rt').read()
        rows=re.split(r'(?m)^LEAK: ByteBuf\.release\(\)',raw)[1:]
        assert len(rows)==2048
        assert set(re.findall('Hint: CASE-churn-([0-9]+)',raw))==set(map(str,range(2048)))
        a=b=both=neither=0
        for r in rows:
            owner='lab.Leaks.abandonDelivery(' in r
            normal='lab.Leaks.finishDelivery(' in r
            assert 'Created at:' in r and 'Hint: LATER-31' in r and owner==('Hint: OWNER-' in r)
            a+=owner
            b+=normal
            both+=owner and normal
            neither+=not(owner or normal)
        print(order,arm,len(rows),a,b,both,neither,sep=',')
