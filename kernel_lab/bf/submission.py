from pathlib import Path
import csv
from collections import Counter
from recover import decode

totals=Counter()
print('arm,submitted_first,barrier_last,count,owner_published_first,owner_retained,last_published_first')
for job in ('one','two','three','four'):
    folder=Path('results/03-BF')/('bf-barrier-'+job)
    for rep in (1,2):
        paired={}
        for arm in ('original','refresh'):
            prefix=folder/f'{rep}-{arm}'
            cases=decode(prefix.with_suffix('.log.gz'))
            schedule={}
            for i,submit,last in csv.reader(prefix.with_suffix('.csv').open()):
                i=int(i)
                schedule[i]=submit
                first,bits,owner=cases[i]
                for a,b in [(submit,last),(submit,'all'),('all','all')]:
                    key=(arm,a,b)
                    totals[key,'n']+=1
                    totals[key,'first']+=first=='O'
                    totals[key,'owner']+=owner
                    totals[key,'match']+=first==last
            assert set(schedule)==set(cases)==set(range(2048))
            assert Counter(schedule.values())=={'O':1024,'R':1024}
            if paired: assert paired==schedule
            paired=schedule
for key in sorted(set(k for k,metric in totals)):
    print(*key,*(totals[key,metric] for metric in ('n','first','owner','match')),sep=',')
