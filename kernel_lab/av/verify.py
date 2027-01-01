from pathlib import Path
from statistics import median
from itertools import groupby
import csv, sys

root=Path("results/03-AV")
out=csv.writer(sys.stdout,lineterminator="\n")
out.writerow("suite loops alloc kind batch arm replies_s B_reply cpu_ns_reply p99_batch_us min_ops max_ops".split())
def read(name):
    with (root/(name+".csv")).open() as fp:
        return list(csv.DictReader(fp))
for suite,nrows in (("results",49),("long",24),("refresh",6),("controls",30)):
    rows=read(suite)
    assert len(rows)==nrows
    key=lambda r: tuple(r[k] for k in ("loops","allocator","kind","batch","arm"))
    for keys,group in groupby(sorted(rows,key=key),key):
        g=list(group)
        if keys[-1].endswith("probe"):
            assert len(g)==1 and int(g[0]["plain_ok"])>0
            continue
        assert sorted(int(r["fork"]) for r in g)==[1,2,3]
        rates=[]; sizes=[]; cpu=[]; p99=[]
        for r in g:
            total=int(r["replies"])
            assert total==(32768 if suite=="results" else 262144)
            assert int(r["plain_ok"])+int(r["hint_ok"])==0
            rates.append(total*1e9/int(r["elapsed_ns"]))
            sizes.append(int(r["allocated"])/total)
            cpu.append(int(r["cpu_ns"])/total)
            p99.append(int(r["p99_batch_ns"])/1e3)
        out.writerow([suite,*keys,round(median(rates)),round(median(sizes)),round(median(cpu)),round(median(p99),1),round(min(rates)),round(max(rates))])
tails=read("tail")+read("refresh-tail")
assert len(tails)==24
for arm in ("original","guard","full","refresh"):
    for hint in ("0","1"):
        rows=[r for r in tails if r["arm"]==arm and r["hint"]==hint]
        assert sorted(int(r["fork"]) for r in rows)==[1,2,3]
        for r in rows:
            assert int(r["calls"])>=int(r["ge8"])>=int(r["ge32"])>=int(r["ge128"])
            assert int(r["max"])>=int(r["p99"])
        print(arm,hint,median(int(r["p99"]) for r in rows),max(int(r["max"]) for r in rows),
              sum(int(r["ge128"]) for r in rows),file=sys.stderr)
for f in ("checks.txt","refresh-checks.txt"):
    s=(root/f).read_text()
    assert s.count("PASS")==6 and s.count("slowCallbacks=500 exceptions=250")==5
assert "5 tests successful" in (root/"refresh-junit.txt").read_text()
