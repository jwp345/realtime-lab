"""Recheck 03-AA and AB CSVs. All event times are relative to response capture."""
from collections import defaultdict
import csv
import gzip
import statistics
import sys


def report(path):
    groups = defaultdict(list)
    ids = defaultdict(list)
    with gzip.open(path,'rt') as f:
        for row in csv.DictReader(f):
            case = row.pop('case')
            r = {k:int(v) if v else None for k,v in row.items()}
            ids[case].append(r['id'])
            assert r['rx']==r['read_exit']+r['tail']
            assert r['write_exit']<=r['read_enter']<=r['read_exit']
            if r['wake'] is not None:
                assert r['ep_enter']<=r['wake']<=r['switch_in']<=r['ep_exit']<=r['read_enter']
            groups[case.split('-')[0]].append((case,r))
    for indices in ids.values():
        assert indices==list(range(1,len(indices)+1))
    print(path,'group n median p99 max rx_ge800us linked_same_thread wake_to_run_ge800us')
    for key,rows in groups.items():
        values = sorted(r['rx'] for _,r in rows)
        linked = [(c,r) for c,r in rows if r['wake'] is not None and r['same_tid']==1]
        n = len(values)
        print(key,n,statistics.median(values),values[(99*n+99)//100-1],values[-1],
              sum(v>=800000 for v in values),len(linked),
              sum(r['switch_in']-r['wake']>=800000 for _,r in linked))
        print('1173 ns',[r['rx'] for _,r in rows if r['id']==1173])
        for case,r in linked:
            if r['rx']<800000:
                continue
            points = [0]+[r[k] for k in ['wake','switch_in','ep_exit','read_enter','read_exit','rx']]
            terms = [y-x for x,y in zip(points,points[1:])]
            assert sum(terms)==r['rx']
            print('slow',case,r['id'],r['rx'],'ns segments',terms)


if __name__=='__main__':
    for path in sys.argv[1:]:
        report(path)
