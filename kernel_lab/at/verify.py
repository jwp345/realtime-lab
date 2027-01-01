"""Run from the repository root with Python 3.9+."""
import csv
import json
from pathlib import Path
from statistics import median
import sys

root = Path(sys.argv[1] if len(sys.argv)>1 else "results/03-AT")
bench, checks = root/"bench", root/"checks"
if not bench.is_dir():
    bench = checks = root
arms = ("original", "split", "reuse")
rows = []
for arm, prefix in zip(arms, ("0705d4c","4fbe512","35a0bb9")):
    src = (bench/f"{arm}.hash").read_text().strip()
    assert src.startswith(prefix) and src == (checks/f"{arm}.hash").read_text().strip()
    assert "5 tests successful" in (checks/f"{arm}-junit.txt").read_text()
    for mode in ("4-true","4-false","1024-true","0-true"):
        log = (checks/f"{arm}-{mode}.txt").read_text()
        assert log.rstrip().endswith("PASS") and "closeRace rounds=1000 winners=1000" in log
        if mode.startswith("1024"):
            assert "kept=102400 dropped=0" in log

for spec in "1-shared 4-isolated 2-shared 4-shared 4-hinted 1-deep 4-deep 1-lifecycle".split():
    threads, name = spec.split("-")
    for arm in arms:
        rates, sizes = [], []
        for fork in (1,2,3):
            b, = json.loads((bench/f"{fork}-{arm}-{spec}.json").read_text())
            assert b["benchmark"] == f"lab.RecordBench.{name}" and b["threads"] == int(threads)
            assert b["forks"] == 1 and b["warmupIterations"] == 4 and b["measurementIterations"] == 6
            gc, = [v for k,v in b["secondaryMetrics"].items() if k.endswith("gc.alloc.rate.norm")]
            for m, unit, dst in [(b["primaryMetric"],"ops/s",rates),(gc,"B/op",sizes)]:
                assert m["scoreUnit"] == unit and len(m["rawData"][0]) == 6 and m["score"] > 0
                dst.append(m["score"])
        r, s = median(rates), median(sizes)
        if arm == "original":
            base_r, base_s = r, s
        rows.append([spec,arm,round(r),round(min(rates)),round(max(rates)),round(s,2),
                     round(min(sizes),2),round(max(sizes),2),round(100*(r/base_r-1),1),round(100*(s/base_s-1),1)])
writer = csv.writer(sys.stdout,lineterminator="\n")
writer.writerow("case arm ops_s min_ops_s max_ops_s B_op min_B_op max_B_op throughput_pct alloc_pct".split())
writer.writerows(rows)
