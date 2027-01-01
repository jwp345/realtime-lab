package lab;

import io.netty.util.*;
import java.util.*;
import java.util.concurrent.*;

// Second experiment. No ASM on the classpath. Derive retry counts from per-call allocation,
// then check an independent hint callback count on the hint path.
public class Tail extends Thread implements ResourceLeakHint {
    static String mode;
    static boolean hintMode;
    static final int N=80000;
    final Race.Buffer buffer;
    final CountDownLatch start,ready;
    final int[] sizes=new int[N],callbacks=new int[N];
    final long[] times=new long[N];
    int calls;
    Throwable failure;
    Tail(Race.Buffer b,CountDownLatch r,CountDownLatch s) {
        buffer=b; ready=r; start=s;
    }
    public String toHintString() { calls++; return "constant"; }
    public void run() {
        try {
            ThreadLocalRandom.current().nextInt();
            Race.MX.getCurrentThreadAllocatedBytes();
            ready.countDown();
            start.await();
            for(int i=0;i<N;i++) {
                calls=0;
                long a=Race.MX.getCurrentThreadAllocatedBytes();
                long t=System.nanoTime();
                if(hintMode) buffer.t.record(this);
                else buffer.t.record();
                times[i]=System.nanoTime()-t;
                sizes[i]=(int)(Race.MX.getCurrentThreadAllocatedBytes()-a);
                callbacks[i]=calls;
            }
        } catch(Throwable t) { failure=t; }
    }
    static void runPhase(boolean shared,boolean emit) throws Exception {
        int n=4;
        CountDownLatch r=new CountDownLatch(n),s=new CountDownLatch(1);
        Race.Buffer[] buffers=new Race.Buffer[shared?1:n];
        Arrays.setAll(buffers,i->new Race.Buffer());
        Tail[] workers=new Tail[n];
        for(int i=0;i<n;i++) {
            workers[i]=new Tail(buffers[shared?0:i],r,s);
            workers[i].start();
        }
        if(!r.await(10,TimeUnit.SECONDS)) throw new AssertionError();
        s.countDown();
        for(Tail w:workers) { w.join(); if(w.failure!=null) throw new AssertionError(w.failure); }
        int sum=0;
        for(Race.Buffer b:buffers) {
            b.inspect();
            if(b.depth>32 || (b.depth==0)!=mode.equals("nostack")) throw new AssertionError(b.depth);
            sum+=b.size+b.discarded;
            if (!b.t.close(Race.obj)) throw new AssertionError();
        }
        if(sum!=N*n) throw new AssertionError(sum);
        if(!emit) return;
        int unit=mode.equals("nostack")?48:736;
        for(int i=0;i<n;i++) {
            Tail w=workers[i];
            int exceptions=0,most=-1,at=-1,affected=0,over100=0,over1000=0;
            long attempts=0,bytes=0;
            for(int j=0;j<N;j++) {
                int a=hintMode?w.callbacks[j]:w.sizes[j]/unit;
                if(a<1 || w.sizes[j]!=unit*a) {
                    exceptions++;
                    System.err.printf("%s shared=%s thread=%d index=%d bytes=%d callbacks=%d%n",
                        mode,shared,i,j,w.sizes[j],w.callbacks[j]);
                    continue;
                }
                int failures=a-1;
                if(failures>most) { most=failures; at=j; }
                if(failures>0) affected++;
                if(failures>=100) over100++;
                if(failures>=1000) over1000++;
                attempts+=a;
                bytes+=w.sizes[j];
            }
            long slow=w.times[at];
            Arrays.sort(w.times);
            System.out.printf("%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d%n",
                mode,shared?"shared":"private",i,N,unit,exceptions,attempts,bytes,affected,over100,over1000,most,
                slow,w.times[N/2-1],w.times[N*99/100-1],w.times[N*999/1000-1],w.times[N-1]);
        }
    }
    public static void main(String[] args) throws Exception {
        ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.PARANOID);
        mode=args[0]; hintMode=!mode.equals("bytes");
        System.out.println("mode,shape,thread,n,unit,excluded,attempts,bytes,affected,ge100,ge1000,max_retry,ns_at_max_retry,p50_ns,p99_ns,p999_ns,max_ns");
        runPhase(false,false);
        runPhase(true,false);
        runPhase(false,true);
        runPhase(true,true);
    }
}
