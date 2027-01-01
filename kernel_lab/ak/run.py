"""Measure a fresh JVM per trial. The echo client uses no external instrumentation."""
import csv
import gzip
import os
from pathlib import Path
import platform
import socket
import subprocess as sp
import sys
import time

modes=['cold','off','random','early','preload','prime']
n=1100


def run(cp,mode):
    cmd=['java','-Xms64m','-Xmx128m','-XX:ActiveProcessorCount=2']
    if mode!='random':
        cmd.append('-Dio.netty.leakDetection.samplingInterval=1')
    cmd.extend(['-cp',str(cp)+':'+str(cp)+'/*','FirstSample',mode])
    p=sp.Popen(cmd,stdout=sp.PIPE,text=True)
    try:
        port,init=map(int,p.stdout.readline().split())
        rtts=[]
        with socket.create_connection(('127.0.0.1',port),timeout=5) as s:
            s.setsockopt(socket.IPPROTO_TCP,socket.TCP_NODELAY,1)
            for _ in range(n):
                a=time.monotonic_ns()
                s.sendall(b'x')
                b=s.recv(1)
                rtts.append(time.monotonic_ns()-a)
                assert b==b'x'
        text,_=p.communicate(timeout=8)
        assert p.returncode==0
    finally:
        if p.poll() is None:
            p.kill()
            p.wait()
    rows=[(i+1,*line.split(),rtts[i]) for i,line in enumerate(text.splitlines())]
    assert len(rows)==n
    hits=[i for i,alloc,kind,rtt in rows if kind=='SimpleLeakAwareByteBuf']
    if mode!='random':
        assert hits==({'early':[100,523,923],'off':[]}.get(mode,[523,923])),hits
    print(mode,'hits',len(hits),'first',hits[:2],'alloc/rtt',[(rows[i-1][1],rows[i-1][3]) for i in (523,923)],flush=True)
    return init,rows


if __name__=='__main__':
    directory,version,count,target=sys.argv[1:5]
    if sys.argv[5:]==['--pilot']:
        modes.remove('prime')
    else:
        assert not sys.argv[5:]
    cp=Path(directory)/version
    print(platform.release(),platform.machine(),sp.check_output(['java','-version'],stderr=sp.STDOUT,text=True).splitlines()[0],version)
    with gzip.open(target,'wt') as f:
        out=csv.writer(f,lineterminator='\n')
        out.writerow('block,mode,preload_ns,id,allocation_ns,type,rtt_ns'.split(','))
        for block in range(int(count)):
            offset=block%len(modes)
            order=modes[offset:]+modes[:offset]
            for mode in order:
                init,rows=run(cp,mode)
                out.writerows((block+1,mode,init,*row) for row in rows)
                f.flush()
