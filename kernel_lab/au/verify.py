import csv
import itertools
import re
import sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv)>1 else "results/03-AU")
rows = list(csv.DictReader((root/"runs.csv").open()))
assert len(rows)==54
out = csv.writer(sys.stdout,lineterminator="\n")
out.writerow("level loops producer allocator messages successful failed failure_pct min_pct max_pct failed_n8plus attempts_n8plus extra_per_1000_messages".split())
for level, (loops, producer), allocator in itertools.product(
        ["simple","advanced","paranoid"], [("1","inside"),("4","inside"),("4","outside")], ["pooled","unpooled"]):
    group = [r for r in rows if (r["level"],r["loops"],r["producer"],r["allocator"])==(level,loops,producer,allocator)]
    assert sorted(r["fork"] for r in group)==["1","2","3"]
    def total(key):
        return sum(int(r[key]) for r in group)
    rates=[]
    ok=fail=0
    for r in group:
        a,b,c,d,e,f = map(int,list(r.values())[7:])
        assert b==0
        if level=="simple":
            assert a+b+c+d+e+f==0
        else:
            assert a>0 and int(r["threads"])==int(loops)+(producer=="outside")
            if loops=="1":
                assert d+f==0
            rates.append(100*(b+d+f)/(a+b+c+d+e+f))
        ok+=a+c+e
        fail+=b+d+f
    messages=total("messages")
    out.writerow([level,loops,producer,allocator,messages,ok,fail,
                  *([round(x,3) for x in [100*fail/(ok+fail),min(rates),max(rates)]] if rates else ["NA"]*3),
                  total("fail8plus"),total("ok8plus")+total("fail8plus"),round(1000*fail/messages,2)])
    if level!="simple" and loops=="4" and producer=="inside":
        row,counts,*samples=(root/f"{level}-{allocator}.txt").read_text().splitlines()
        roots,hits,parent,other=map(int,re.findall(r"\d+",counts))
        assert roots>=hits and parent>=hits and other==0 and parent==sum(map(int,row.split(",")[8::2]))
        assert samples and (level!="paranoid" or roots==4096)
