"""03-AH offline checks. Run with --pack only when regenerating from private captures."""
from bisect import bisect_left
import csv
import gzip
from itertools import accumulate
from pathlib import Path
import re
from statistics import median
import sys

root = Path(__file__).resolve().parents[1]
results = root/'results'
cases = 'quietsplit401 quietbase402 quietbase403 quietsplit404 quietbase405 quietsplit406 quietbase407 quietsplit408 quietbase409'.split()
dest = results/'03-AH.csv.gz'


def pack():
    with gzip.open(dest,'wt') as f:
        print('case,id,getp_ns,parts_ns,events',file=f)
        for case in cases:
            base = root/'bin'/case
            log = base.with_suffix('.log').read_text()
            counts = re.findall(r'^entries (\d+) (\d+)',log,re.M)
            assert len(counts)==2 and all(x==y for x,y in counts)
            raw = base.with_suffix('.data.ah').read_text()
            print(case,'buffers',counts,'requests',len(base.with_suffix('.data').read_text().splitlines()),
                  'linked',len(raw.splitlines()))
            f.write(raw)


def overlap(tag,case,idx,inner=None):
    with gzip.open(results/(tag+'-go.csv.gz'),'rt') as f:
        r, = [r for r in csv.DictReader(f) if r['case']==case and r['id']==idx]
    origin = int(r['resp_ns'])+int(r['ep_exit'])
    start = sum(int(r[k]) for k in ('epback','ready','pollback'))
    end = start+int(r['getp'])
    if inner:
        start,end = start+inner[0],start+inner[1]
    log = (results/(tag+'.txt')).read_text()
    lo,hi = map(int,re.search('^'+case+r' switches .* padded (-?\d+) (-?\d+)',log,re.M).groups())
    with gzip.open(results/(tag+'-host.csv.gz'),'rt') as f:
        pauses = [(int(p['out_ns'])-origin,int(p['in_ns'])-origin) for p in csv.DictReader(f)
                  if p['case']==case]
    pauses = [(a,b) for a,b in pauses if b>start+lo and a<end+hi]
    # The same shift must apply to both ends and every pause.
    shifts = {lo,hi}|{t-v for a,b in pauses for t in (a,b) for v in (start,end) if lo<=t-v<=hi}
    totals = [sum(max(0,min(b,end+s)-max(a,start+s)) for a,b in pauses) for s in shifts]
    print(case,idx,'window',start,end,'pauses',pauses,'off range',min(totals),max(totals))
    if tag=='03-AG':
        assert (start,end,min(totals),max(totals))==(5000,139000,0,17600)
    else:
        assert (start,end,min(totals),max(totals))==(12000,214000,0,34506)


if '--pack' in sys.argv:
    pack()
overlap('03-AG','quiet307','369')
overlap('03-AH','quietsplit408','1868',(4000,206000))
with gzip.open(dest,'rt') as f:
    data = list(csv.DictReader(f))
assert len(set((r['case'],r['id']) for r in data))==len(data)
assert set(r['case'] for r in data)==set(cases)
for case in cases+['base','split']:
    group = [r for r in data if case in r['case']]
    gaps = []
    for r in group:
        gap = int(r['getp_ns'])
        parts = list(map(int,r['parts_ns'].split('+')))
        assert sum(parts)==gap
        markers = ['pollback1']+(['clockin','clockout','lockin','lockout'] if 'split' in case else [])+['getp0']
        events = [(int(t),k) for t,k in (s.split('/') for s in r['events'].split())]
        assert [(t,k) for t,k in events if k in markers]==list(zip(accumulate([0]+parts),markers))
        if case=='quietsplit401' and r['id']=='750':
            j = events.index((7000,'lockin'))
            assert events[j+1]==(172000,'arch_uprobe_pre_xol')
        if case=='quietbase403' and r['id']=='299':
            assert events[1:4]==[(0,'arch_uprobe_pre_xol'),(147000,'uprobe_notify_resume'),(147000,'arch_uprobe_post_xol')]
        if case=='quietsplit408' and r['id']=='1868':
            j = events.index((4000,'uprobe_notify_resume'))
            assert events[j+1]==(206000,'arch_uprobe_post_xol')
            assert not any(k in ('out','in') for t,k in events)
        if gap>=134000 and case in cases:
            print('long',case,r['id'],gap,max((b-a,k,l) for (a,k),(b,l) in zip(events,events[1:])))
        gaps.append(gap)
    gaps.sort()
    print(case,len(gaps),'median',median(gaps),'p99',gaps[(99*len(gaps)-1)//100],
          'max',gaps[-1],'id',next(r['id'] for r in group if int(r['getp_ns'])==gaps[-1]),
          '>=134us',len(gaps)-bisect_left(gaps,134000))
