"""Recover the two writers' publication order and all subsequent replacement decisions."""
from pathlib import Path
import gzip
import re
import sys
from collections import Counter


def decode(path):
    cases={}
    for msg in gzip.open(path,'rt').read().split("LEAK: ByteBuf.release()")[1:]:
        case=re.search(r'Hint: CASE-churn-(\d+)\n',msg)
        if not case:
            continue
        i=int(case[1])
        assert i not in cases and 'Created at:' in msg and 'duplicates' not in msg
        accesses=msg.split('Created at:')[0]
        records=re.split(r'(?m)^#\d+:\s*',accesses)[1:]
        steps=[]
        for r in reversed(records):
            if 'abandonDelivery(' in r:
                assert f'Hint: OWNER-churn-{i}\n' in r
                steps.append('O')
            elif 'finishDelivery(' in r:
                steps.append('R')
            elif 'Hint: CASE-' in r:
                steps.append('C')
            elif 'Hint: LATER-' in r:
                steps.append(int(re.search(r'Hint: LATER-(\d+)',r)[1]))
            else:
                assert 'Leaks.produce(' in r
                steps.append('T')
        assert steps[:2]==['C','T'] and steps[2] in ('O','R') and steps[-1]==31
        first=steps[2]
        second='R' if first=='O' else 'O'
        # Only the immediately following publication can evict a record.
        bits=''.join('0' if prev in steps else '1' for prev in [second]+list(range(31)))
        chain=['C','T',first,second]
        for k,bit in enumerate(bits):
            if bit=='1': chain.pop()
            chain.append(k)
        assert chain==steps
        assert int(re.search(r'(\d+) leak records were discarded because the leak record count',msg)[1])==bits.count('1')
        cases[i]=(first,bits,int('O' in steps))
    return cases


if __name__=='__main__':
    dest=Path(sys.argv[1])
    dest.mkdir(parents=True,exist_ok=True)
    for arm in ('original','refresh'):
        cases=decode(Path('results/03-BE/be-logs-4')/(arm+'-quality.log.gz'))
        assert set(cases)==set(range(512))
        with (dest/(arm+'.csv')).open('w') as f:
            print('id,first,replace_bits,owner',file=f)
            for i,(first,bits,owner) in sorted(cases.items()):
                print(i,first,bits,owner,file=f,sep=',')
        print(arm,Counter((a,b[0]) for a,b,c in cases.values()),sum(c for a,b,c in cases.values()))
