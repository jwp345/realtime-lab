"""Normalize the per-run artifacts and verify all AX pairs. Python 3.10+."""
import csv
import json
import math
import statistics as st
import sys
from pathlib import Path

ROOT = Path("results/03-AX")
RAW = ROOT / "raw"
HASHES = {
    "original": "0705d4cb057c4998c9062b35a8b3e2193a486a6f",
    "refresh": "6c86936eb27142a8f6d81a495ac86a816cb37044",
    "ResourceLeakDetectorBenchmark": "e10af5bf6148ee6e956eba80cfc24bd1b3997841",
    "ResourceLeakDetectorRecordBenchmark": "98031e48abeacbad5a50ced5b29f21e780d3b7ca",
    "AbstractMicrobenchmarkBase": "ba45ddcc52cbaeed0f792a481f7050bf216402f1",
    "AbstractMicrobenchmark": "20f7b18b14844a567dec6c86ec46a6080731aa94",
}
official = [f"{name}-1-{n}" for name in ("record","recordWithHint") for n in (8,16)]
controls = official + ["isolated-1","shared-1","hinted-1"]
specs = official + ["open-1"] + [f"{name}-{n}" for name in ("isolated","shared","hinted")
                                 for n in (1,2,4,8,16)]

def order(pair):
    return ("original","refresh") if pair in (1,4,6,7) else ("refresh","original")

def collect(src):
    RAW.mkdir(exist_ok=True, parents=True)
    for spec in specs:
        d = src / ("ax-" + spec)
        hashes = {p.stem:p.read_text().strip() for p in d.glob("*.hash")}
        assert hashes == HASHES, (spec,hashes)
        assert len(list(d.glob("*.json"))) == 16
        meta = dict(spec=spec,hashes=hashes,env=(d/"env.txt").read_text().splitlines())
        rows = [meta]
        for pair in range(1,9):
            for arm in order(pair):
                tag = f"{pair}-{arm}"
                result, = json.loads((d/(tag+".json")).read_text())
                lines = (d/(tag+".txt")).read_text().splitlines()
                rows.append(dict(pair=pair,arm=arm,log=lines,jmh=result))
        (RAW/(spec+".jsonl")).write_text("".join(json.dumps(r,separators=(",",":"))+"\n" for r in rows))

# For df=7, t=sqrt(7)*tan(theta) gives a density proportional to cos(theta)^6.
def cdf(t):
    x = math.atan(t/math.sqrt(7))
    return .5 + (10*x + 7.5*math.sin(2*x) + 1.5*math.sin(4*x) + math.sin(6*x)/6)/(10*math.pi)

def quantile(p):
    a,b = 0.,50.
    for _ in range(80):
        x = (a+b)/2
        if cdf(x) < p:
            a=x
        else:
            b=x
    return (a+b)/2

def interval(logs,critical):
    assert len(logs)==8
    mean = st.mean(logs)
    width = critical*st.stdev(logs)/math.sqrt(8)
    return [math.exp(x) for x in (mean-width,mean,mean+width)]

def save(name,rows):
    with (ROOT/name).open("w",newline="") as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator="\n")
        w.writeheader()
        w.writerows(rows)

def check(spec,entry):
    b=entry["jmh"]
    name,n,*param=spec.split("-")
    bench = "Record" if param else "" if name=="open" else "Contention"
    assert b["benchmark"] == f"io.netty.microbench.util.ResourceLeakDetector{bench}Benchmark.{name}"
    if param:
        assert b["params"]["recordTimes"] == param[0]
    assert b["threads"]==int(n) and b["forks"]==1 and b["mode"]=="thrpt"
    assert b["jmhVersion"]=="1.36" and b["jdkVersion"].startswith("21")
    assert b["warmupIterations"]==10 and b["measurementIterations"]==15
    assert b["warmupTime"]==b["measurementTime"]=="500 ms"
    assert {"-Djmh.executor=CUSTOM","-XX:+UseG1GC","-Xms768m","-Xmx768m",
            "-Dio.netty.leakDetection.level=disabled","-Dio.netty.leakDetection.targetRecords=4",
            "-Djmh.executor.class=io.netty.microbench.util.AbstractMicrobenchmark$HarnessExecutor"} <= set(b["jvmArgs"])
    m=b["primaryMetric"]
    gc, = [v for k,v in b["secondaryMetrics"].items() if k.endswith("gc.alloc.rate.norm")]
    assert m["scoreUnit"]=="ops/s" and gc["scoreUnit"]=="B/op"
    for metric in (m,gc):
        values, = metric["rawData"]
        assert len(values)==15 and math.isclose(metric["score"],st.mean(values),rel_tol=1e-7)
    assert m["score"]>0 and gc["score"]>=0
    assert len([s for s in entry["log"] if s.startswith("# Warmup")])==10
    assert len([s for s in entry["log"] if s.startswith("Iteration")])==15
    return m["score"],gc["score"],m["rawData"][0]

def analyze():
    crit = quantile(.975)
    assert abs(crit-2.36462425)<1e-7
    family = quantile(1-.05/len(controls))
    print("df=7 critical values:",crit,family)
    summary, pairs = [], []
    for spec in specs:
        meta,*entries = map(json.loads,(RAW/(spec+".jsonl")).read_text().splitlines())
        assert meta["spec"]==spec and meta["hashes"]==HASHES and len(entries)==16
        assert "Linux" in meta["env"][0]
        obs = []
        for pair in range(1,9):
            arms = entries[2*pair-2:2*pair]
            assert tuple(e["arm"] for e in arms)==order(pair)
            assert all(e["pair"]==pair for e in arms)
            data = {e["arm"]:check(spec,e) for e in arms}
            old,a,x=data["original"]
            new,b,y=data["refresh"]
            obs.append(dict(case=spec,pair=pair,first=order(pair)[0],original=old,refresh=new,
                B_original=a,B_refresh=b,ratio=new/old,
                early=st.mean(y[:5])/st.mean(x[:5]),late=st.mean(y[-5:])/st.mean(x[-5:])))
        pairs.extend(obs)
        logs = [math.log(r["ratio"]) for r in obs]
        lo,ratio,hi = interval(logs,crit)
        bound = interval(logs,family)[0] if spec in controls else None
        def gm(k,first=None):
            return st.geometric_mean(r[k] for r in obs if not first or r["first"]==first)
        def med(k):
            return round(st.median(r[k] for r in obs),3)
        row=dict(case=spec,original_ops=med("original"),refresh_ops=med("refresh"),
                 original_B=med("B_original"),refresh_B=med("B_refresh"),
                 ratio=round(ratio,5),low=round(lo,5),high=round(hi,5),
                 family_low=round(bound,5) if bound else "",
                 margin="pass" if bound and bound>.95 else "unclear" if bound else "",
                 wins=sum(x>0 for x in logs),old_first=round(gm("ratio","original"),5),
                 new_first=round(gm("ratio","refresh"),5),
                 early=round(gm("early"),5),late=round(gm("late"),5),
                 cpus=meta["env"][-2],cpu=meta["env"][-1].split(":")[-1].strip(),
                 jdk=entries[0]["jmh"]["jdkVersion"])
        summary.append(row)
    save("summary.csv",summary)
    save("pairs.csv",pairs)
    print("verified",len(summary),"conditions",len(pairs),"pairs")

if __name__=="__main__":
    if len(sys.argv)>1:
        collect(Path(sys.argv[1]))
    analyze()
