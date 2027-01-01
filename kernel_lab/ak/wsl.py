"""WSL path crossover. Run from the repository root, with compiled classes and four jars."""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess as sp
import shutil
import os
import sys

v='4.1.142.Final'
with TemporaryDirectory() as tmp:
    d=Path(tmp)
    lib=Path('bin/ak')
    shutil.copytree(lib/v,d/v)
    shutil.copytree('../../work/jre',d/'jre',symlinks=True)
    env=dict(os.environ,PATH=str(d/'jre/bin')+':'+os.environ['PATH'])
    for label,cp in [('linux',d),('mount',lib)]:
        name=lib/('wsl-'+label)
        with name.with_suffix('.txt').open('w') as f:
            sp.run(['findmnt','-n','-o','FSTYPE','-T',cp],stdout=f,check=True)
            sp.run([sys.executable,'-Bu','kernel_lab/ak/run.py',cp,v,'5',name.with_suffix('.csv.gz'),'--pilot'],
                   env=env,stdout=f,check=True)
        print(label,'done',flush=True)
