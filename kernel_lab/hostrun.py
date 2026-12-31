"""03-AD. Host time brackets and guest request timestamps."""
from contextlib import contextmanager, redirect_stdout
import csv
import sys
import time
from pathlib import Path
from dispatch import instrument,report
from cpuplace import trial

pipe = sys.stdout


def sync(label):
    print(label,file=pipe,flush=True)
    for i in range(100):
        assert input()=='stamp'
        print(time.time_ns(),file=pipe,flush=True)


@contextmanager
def paired(inst,exe):
    with instrument(inst,exe):
        print('probes',file=pipe,flush=True)
        assert input()=='go'
        yield


def timestamps(d,case,rows,dest):
    report(d,case,rows,dest)
    origin = int((d/'client').read_text().splitlines()[300].split()[0])
    with open(dest+'.resp','w') as f:
        for r in csv.reader((d/'data').open()):
            print(origin+sum(map(int,r[4:5]+r[6:9])),file=f)


if __name__=='__main__':
    case = sys.argv[1]
    assert case.startswith(('same','apart'))
    dest = 'bin/'+case+'.data'
    assert not Path(dest).exists()
    sync('begin')
    assert input()=='go'
    with open('bin/'+case+'.log','w') as log, redirect_stdout(log):
        trial(case,dest,paired,timestamps)
    sync('done')
