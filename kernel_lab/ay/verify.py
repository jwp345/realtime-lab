"""Rebuild tables from JCStress's final, cross-configuration summaries only."""
from pathlib import Path
import csv
import re
import sys

root=Path(sys.argv[1] if len(sys.argv)>1 else "results/03-AY")
expected={
    "Publish":{"0","1"},
    "Retry":{"0,2","1,2","2,2"},
    "Plain":{"0,2","1,2","2,2"},
    "Close":{"0,1,1","1,0,1"},
    "Writers":{"1,1,1","1,1,2","1,2,2","2,1,1"},
    "Report":{"0,1","1,1","2,1"},
    "Replace":{"4,2","5,1","6,0"},
}
hashes={"original":"0705d4cb057c4998c9062b35a8b3e2193a486a6f",
        "refresh":"6c86936eb27142a8f6d81a495ac86a816cb37044"}
scores=[]
detail=[]
for arch,machine,jvm in [("X64","x86_64","amd64"),("ARM64","aarch64","aarch64")]:
    for arm,sha in hashes.items():
        d=root/("ay-"+arch+"-"+arm)
        env=(d/"env.txt").read_text()
        assert machine in env and "os.arch = "+jvm in env
        assert (d/"source.hash").read_text().strip()==sha
        stats={test:0 for test in expected}
        seen={test:set() for test in expected}
        retry=read=published=total=0
        jobs=[(d,set(expected))]
        if arch=="X64" and (root/(d.name+"-smt")).is_dir():
            assert "No matching tests" in (d/"off.txt").read_text()
            jobs=[(d,set(expected)-{"Plain","Close"}),(root/(d.name+"-smt"),{"Plain","Close"})]
        forks=0
        for folder,selection in jobs:
          assert (folder/"source.hash").read_text().strip()==sha
          assert machine in (folder/"env.txt").read_text() and "os.arch = "+jvm in (folder/"env.txt").read_text()
          for mode in ("tiered","c2","int","off"):
            if mode=="off" and "Close" not in selection: continue
            required={"Close"} if mode=="off" else selection
            log=(folder/(mode+".txt")).read_text()
            n=int(re.findall(r"\(Results: (\d+) planned;",log)[-1])
            assert n>=len(required)*(1 if mode=="int" else 2)
            forks+=n
            assert f"{n} planned; {n} passed, 0 failed, 0 soft errs, 0 hard errs" in log,(arm,arch,mode)
            assert "trackClose="+("false" if mode=="off" else "true") in log
            if mode=="int": assert "-Xint" in log
            if mode=="c2": assert "-XX:-TieredCompilation" in log
            tail=log.split("RUN RESULTS:")[-1]
            assert "Failed tests: No matches." in tail and "Error tests: No matches." in tail
            tests=set()
            for block in tail.split("[OK] lab.Races.")[1:]:
                test=block.splitlines()[0].strip()
                tests.add(test)
                rows=re.findall(r"^\s*(-?\d+(?:, -?\d+)*)\s+([0-9,]+)\s+\S+%\s+Acceptable\s",block,re.M)
                obs={k.replace(" ",""):int(v.replace(",","")) for k,v in rows}
                assert set(obs)==expected[test] and sum(obs.values())>0,(test,obs)
                for k,v in obs.items():
                    detail.append([arch,arm,mode,test,k,v])
                    if v: seen[test].add(k)
                    stats[test]+=v
                    total+=v
                if test=="Retry": read+=obs["2,2"]
                if test=="Publish": published+=obs["1"]
                if test=="Writers": retry+=obs["1,2,2"]+obs["2,1,1"]
            assert tests==required,(tests,required)
        missing={t:expected[t]-seen[t] for t in expected if seen[t]!=expected[t]}
        assert retry and read and published
        scores.append([arch,arm,total,*stats.values(),published,read,retry])
        print(scores[-1],"missing",missing,"passed",forks)
        if arm=="refresh":
            mutant=(jobs[-1][0]/"mutant.txt").read_text()
            assert "1 failed, 0 soft errs, 0 hard errs" in mutant
            assert "Forbidden" in mutant.split("RUN RESULTS:")[-1]
for name,header,data in [("summary",["arch","arm","samples",*expected,"sawPublished","sawRetry","writersRetried"],scores),
                         ("outcomes",["arch","arm","mode","test","outcome","samples"],detail)]:
    with (root/(name+".csv")).open("w",newline="") as f:
        w=csv.writer(f,lineterminator="\n")
        w.writerow(header)
        w.writerows(data)
