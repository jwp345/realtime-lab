package lab;

import com.sun.management.ThreadMXBean;
import io.netty.util.*;
import java.lang.management.ManagementFactory;
import java.lang.reflect.Field;
import java.util.Arrays;
import java.util.concurrent.*;

public final class Race {
    static final ThreadMXBean MX=(ThreadMXBean)ManagementFactory.getThreadMXBean();
    static final ResourceLeakDetector<Object> detector=new ResourceLeakDetector<>(Object.class,1);
    static final boolean probe=Boolean.getBoolean("probe");
    static final Object obj=new Object();
    static final String kind=probe?"probe":"plain";

    static Field field(Class<?> c,String name) throws Exception {
        Field f=c.getDeclaredField(name); f.setAccessible(true); return f;
    }
    static class Buffer {
        final ResourceLeakTracker<Object> t=detector.track(obj);
        int size,depth,discarded;
        void inspect() throws Exception {
            Object r=field(t.getClass(),"head").get(t);
            depth=field(Throwable.class,"depth").getInt(r);
            size=field(r.getClass(),"pos").getInt(r);
            discarded=field(t.getClass(),"droppedRecords").getInt(t);
            Field next=field(r.getClass(),"next");
            int len=0;
            while(r!=null) { len++; r=next.get(r); }
            if (len!=size+2) throw new AssertionError("chain includes creation and BOTTOM");
        }
    }
    static final class Worker extends Thread {
        final CountDownLatch ready,start;
        final Buffer buffer;
        final int iterations,extra;
        final long[] histogram=new long[1025];
        int made,ok,failed,streak,max,hints;
        long begin,end,bytes;
        Throwable error;
        final ResourceLeakHint hint;
        Worker(CountDownLatch ready,CountDownLatch start,Buffer b,int iterations,int extra,
               CountDownLatch arrived,CountDownLatch proceed) {
            this.ready=ready; this.start=start; buffer=b;
            this.iterations=iterations; this.extra=extra;
            hint=arrived==null?null:()->{
                if (++hints==1) {
                    arrived.countDown();
                    try {
                        if (!proceed.await(10,TimeUnit.SECONDS)) throw new AssertionError("hint timeout");
                    } catch(InterruptedException e) { throw new AssertionError(e); }
                }
                return "shared";
            };
        }
        void record(int d) {
            if (d>0) record(d-1);
            else if(hint==null) buffer.t.record();
            else buffer.t.record(hint);
        }
        public void run() {
            try {
                MX.getCurrentThreadAllocatedBytes();
                ThreadLocalRandom.current().nextInt();
                ready.countDown(); start.await();
                begin=System.nanoTime();
                long before=MX.getCurrentThreadAllocatedBytes();
                for(int i=0;i<iterations;i++) record(extra);
                bytes=MX.getCurrentThreadAllocatedBytes()-before;
                end=System.nanoTime();
            } catch(Throwable t) { error=t; }
        }
    }
    public static void constructed() { ((Worker)Thread.currentThread()).made++; }
    public static void cas(boolean success) {
        Worker w=(Worker)Thread.currentThread();
        if(success) {
            w.ok++; w.histogram[Math.min(1024,w.streak)]++;
            w.max=Math.max(w.max,w.streak); w.streak=0;
        } else { w.failed++; w.streak++; }
    }
    static void run(String shape,int threads,int count,int extra,boolean report) throws Exception {
        boolean isolated=shape.equals("private"), closing=shape.equals("closing");
        boolean gate=shape.equals("forced") || closing;
        CountDownLatch ready=new CountDownLatch(threads),start=new CountDownLatch(1);
        CountDownLatch arrived=gate?new CountDownLatch(threads):null, proceed=gate?new CountDownLatch(1):null;
        Buffer[] b=new Buffer[isolated?threads:1];
        Arrays.setAll(b,i->new Buffer());
        Worker[] ws=new Worker[threads];
        for(int i=0;i<threads;i++) {
            ws[i]=new Worker(ready,start,b[isolated?i:0],count,extra,arrived,proceed);
            ws[i].start();
        }
        if(!ready.await(10,TimeUnit.SECONDS)) throw new AssertionError();
        start.countDown();
        if(gate) {
            if(!arrived.await(10,TimeUnit.SECONDS)) throw new AssertionError("gate");
            if(closing && !b[0].t.close(obj)) throw new AssertionError("close");
            proceed.countDown();
        }
        long[] hist=new long[1025];
        long first=Long.MAX_VALUE,last=0,bytes=0;
        int calls=threads*count,made=0,ok=0,failed=0,max=0,hints=0,kept=0,drops=0,depth=0;
        for(Worker w:ws) {
            w.join();
            if(w.error!=null) throw new AssertionError(w.error);
            made+=w.made; ok+=w.ok; failed+=w.failed; hints+=w.hints;
            max=Math.max(max,w.max); first=Math.min(first,w.begin); last=Math.max(last,w.end); bytes+=w.bytes;
            for(int i=0;i<hist.length;i++) hist[i]+=w.histogram[i];
        }
        if(!closing) for(Buffer x:b) {
            x.inspect();
            if(depth!=0 && depth!=x.depth) throw new AssertionError("depth");
            depth=x.depth; kept+=x.size; drops+=x.discarded;
            if(!x.t.close(obj)) throw new AssertionError("close");
        }
        if(!closing && kept+drops!=calls) throw new AssertionError("publication");
        if(probe && (made!=ok+failed || ok!=(closing?0:calls) || Arrays.stream(hist).sum()!=ok))
            throw new AssertionError("counters");
        if(gate && (hints!=(closing?1:3) || probe && (failed!=1 || made!=hints)))
            throw new AssertionError("forced interleaving");
        if(!report) return;
        StringBuilder h=new StringBuilder();
        for(int i=0;i<hist.length;i++) if(hist[i]>0) h.append(i).append(':').append(hist[i]).append('|');
        System.out.printf("%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%s%n",
            kind,shape,threads,extra,calls,depth,last-first,bytes,kept,drops,hints,
            probe?made:-1,probe?ok:-1,probe?failed:-1,probe?max:-1,probe?hist[0]:-1,h);
    }
    public static void main(String[] args) throws Exception {
        ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.PARANOID);
        if(!MX.isThreadAllocatedMemoryEnabled()) throw new AssertionError();
        System.out.println("mode,shape,threads,extra,calls,depth,ns,bytes,kept,dropped,hints,made,ok,failed,max,first,hist");
        run("forced",2,1,0,true);
        run("closing",1,1,0,true);
        for(int d:new int[]{0,32}) {
            run("private",4,12000,d,false);
            run("shared",4,12000,d,false);
            int[] groups=d==0?new int[]{1,2,4,8}:new int[]{4};
            for(int n:groups) {
                for(String shape:args[0].equals("2")?new String[]{"shared","private"}:new String[]{"private","shared"})
                    run(shape,n,40000,d,true);
            }
        }
    }
}
