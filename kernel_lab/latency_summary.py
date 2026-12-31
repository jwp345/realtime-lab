"""Recompute 03-P summaries from the portable per-request log, no root required."""
from collections import defaultdict
import csv
import gzip
from pathlib import Path
import statistics as stats
import sys


def summarize(path):
    runs = defaultdict(list)
    groups = defaultdict(list)
    clock_error = 0
    with gzip.open(path, 'rt') as src:
        for row in csv.DictReader(src):
            run = int(row['run'])
            vals = {k: int(v) for k,v in row.items() if k.endswith('_ns')}
            assert int(row['id']) == len(runs[run])+1
            delta = sum(vals[k+'_ns'] for k in ('go_tx','dispatch','echo','go_rx'))
            clock_error = max(clock_error, abs(delta-vals['rtt_ns']))
            if not runs[run]:
                groups[row['mode']].append(run)
            runs[run].append(vals)
    assert len(runs) == 24 and all(len(g)==3 for g in groups.values())
    assert len(groups) == 8 and clock_error < 50000
    print('requests',sum(map(len,runs.values())), 'max_clock_error_ns',clock_error)
    print('mode run n p99_us max_us max_id stats_overlap_us print_overlap_us first_us max_after_first_us')
    for mode, ids in groups.items():
        for run in ids:
            rows = runs[run]
            rtts = [r['rtt_ns']/1000 for r in rows]
            p99 = sorted(rtts)[(len(rows)*99+99)//100-1]
            i = rtts.index(max(rtts))
            print(mode,run,len(rows),p99,rtts[i],i+1,rows[i]['stats_ns']/1000,
                  rows[i]['print_ns']/1000,rtts[0],max(rtts[1:]))
        spikes = [r for run in ids for r in runs[run] if r['rtt_ns'] >= 4000000]
        print(mode, 'median_max_us',stats.median(max(r['rtt_ns'] for r in runs[j]) for j in ids)/1000,
              'rtt_ge_4ms',len(spikes),'with_stats',sum(r['stats_ns'] > 0 for r in spikes))


if __name__ == '__main__':
    summarize(Path(sys.argv[1] if len(sys.argv)>1 else 'results/03-P.csv.gz'))
