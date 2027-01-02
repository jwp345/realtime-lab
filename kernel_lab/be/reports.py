"""Reconstruct diagnostic outcomes from actual JUL messages, not tracker fields."""
from pathlib import Path
import gzip
import re
from collections import defaultdict
import sys

base=Path(sys.argv[1] if len(sys.argv)>1 else 'results/03-BE')
print('target,arm,case,messages,created,owner,normal,both,neither,owner_first,discard_notice,mean_records')
for target in (4,64):
    for arm in ('original','refresh','drop'):
        for task in ('quality','dedup'):
            path=base/('be-logs-'+str(target))/(arm+'-'+task+'.log.gz')
            raw=gzip.open(path,'rt').read()
            if target==4:
                example=next(s for s in re.split(r'(?m)(?=^LEAK: ByteBuf\.release\(\))',raw)
                             if ('Hint: CASE-forced-0\n' if task=='quality' else 'Hint: CASE-same\n') in s)
                (base/f'{arm}-{task}.txt').write_text('\n'.join(line.rstrip() for line in example.strip().splitlines())+'\n')
            messages=re.split(r'(?m)^LEAK: ByteBuf\.release\(\)',raw)[1:]
            data=defaultdict(list)
            names=set()
            for msg in messages:
                tag=re.findall(r'Hint: CASE-([\w-]+)',msg)
                assert len(tag)==1
                tag=tag[0]
                case='dedup' if task=='dedup' else tag.split('-')[0]
                if task=='quality':
                    assert tag not in names
                    names.add(tag)
                created='Created at:' in msg and 'lab.Leaks.allocatePacket(' in msg
                owner='lab.Leaks.abandonDelivery(' in msg
                normal='lab.Leaks.finishDelivery(' in msg
                assert owner==('Hint: OWNER-' in msg)
                if owner and task=='quality':
                    assert 'Hint: OWNER-'+tag+'\n' in msg
                recs=re.split(r'(?m)^#\d+:\s*',msg)[1:]
                first='lab.Leaks.abandonDelivery(' in recs[0]
                data[case].append((created,owner,normal,owner and normal,not(owner or normal),
                                   first,'discarded' in msg,len(recs)))
            if task=='quality':
                assert names=={f'{s}-{i}' for s,n in [('serial',64),('forced',64),('race',512),('churn',512)] for i in range(n)}
            else:
                assert 1<=len(messages)<=64
            for case,rows in sorted(data.items()):
                sums=[sum(col) for col in zip(*rows)]
                assert sums[0]==len(rows)
                if case=='serial': assert sums[1]==len(rows)
                if case=='forced': assert sums[1]==(0 if arm=='drop' else len(rows))
                print(target,arm,case,len(rows),*sums[:-1],round(sums[-1]/len(rows),2),sep=',')
