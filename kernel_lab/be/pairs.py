from pathlib import Path
from statistics import median
import csv

print("clients,alloc,A,B,wins_rps,median_rps_pct,min_rps_pct,max_rps_pct,wins_p999,median_p999_pct")
for n in [100,1000]:
    for alloc in ['unpooled','pooled']:
        path=Path('results/03-BE')/f'be-{alloc}-{n}'/'hit.csv'
        rows={(int(r[0]),r[1]):r for r in csv.reader(path.open())}
        assert len(rows)==18
        for a,b in [('refresh','original'),('drop','refresh'),('drop','original')]:
            rates=[100*(int(rows[i,b][9])/int(rows[i,a][9])-1) for i in range(1,7)]
            tail=[100*(int(rows[i,a][16])/int(rows[i,b][16])-1) for i in range(1,7)]
            print(n,alloc,a,b,sum(x>0 for x in rates),round(median(rates),2),
                  round(min(rates),2),round(max(rates),2),sum(x<0 for x in tail),round(median(tail),2),sep=',')
