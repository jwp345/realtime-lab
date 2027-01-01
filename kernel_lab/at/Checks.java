package lab;

import io.netty.util.*;
import java.lang.reflect.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public final class Checks {
    static final Object OBJ=new Object();
    static final ResourceLeakDetector<Object> DETECTOR=new ResourceLeakDetector<>(Object.class,1);
    static final ExecutorService POOL=Executors.newFixedThreadPool(8);
    static final int TARGET=Integer.getInteger("io.netty.leakDetection.targetRecords",4);
    static final boolean CLOSE=Boolean.parseBoolean(System.getProperty("io.netty.leakDetection.trackClose","true"));
    static final Class<?> NODE=type("TraceRecord"), LEAK=type("DefaultResourceLeak");
    static final Field HEAD=field(LEAK,"head"), DROPS=field(LEAK,"droppedRecords");
    static final Field NEXT=field(NODE,"next"), POS=field(NODE,"pos");
    static final boolean SPLIT=!Throwable.class.isAssignableFrom(NODE);
    static final Field SNAP=SPLIT?field(NODE,"snapshot"):null;
    static final Field HINT=field(SPLIT?type("TraceSnapshot"):NODE,"hintString");
    static final String ARM=SPLIT?"split":Modifier.isFinal(NEXT.getModifiers())?"original":"reuse";

    static Class<?> type(String name) {
        try { return Class.forName("io.netty.util.ResourceLeakDetector$"+name); }
        catch(Exception e) { throw new AssertionError(e); }
    }
    static Field field(Class<?> type,String name) {
        try { Field f=type.getDeclaredField(name); f.setAccessible(true); return f; }
        catch(Exception e) { throw new AssertionError(e); }
    }
    static void check(boolean ok,String msg) { if(!ok) throw new AssertionError(msg); }
    static void await(CountDownLatch l) {
        try { check(l.await(10,TimeUnit.SECONDS),"latch timeout"); }
        catch(Exception e) { throw new AssertionError(e); }
    }
    static void join(List<Future<?>> fs) throws Exception {
        for(Future<?> f:fs) f.get(15,TimeUnit.SECONDS);
    }
    static ResourceLeakTracker<Object> fresh() { return DETECTOR.track(OBJ); }
    static String hint(Object node) throws Exception { return (String)HINT.get(SPLIT?SNAP.get(node):node); }

    // Read the volatile head once, then walk only that version without blocking the writers.
    static int walk(Object h,Object creation,boolean verifyNames) throws Exception {
        int n=POS.getInt(h);
        check(n>=0 && n<=512,"published position");
        Set<String> seen=verifyNames?new HashSet<>():null;
        for(int p=n;p>0;p--) {
            check(POS.getInt(h)==p,"position changed");
            String s=hint(h);
            check(s!=null && s.startsWith("W"),"uninitialized hint");
            if(verifyNames) check(seen.add(s),"duplicate");
            h=NEXT.get(h);
        }
        check(h==creation && POS.getInt(h)==0,"lost creation");
        Object bottom=NEXT.get(h);
        check(POS.getInt(bottom)==-1 && NEXT.get(bottom)==null,"broken sentinel");
        return n;
    }
    static void writers(int rounds) throws Exception {
        long reads=0,kept=0,lost=0;
        for(int round=0;round<rounds;round++) {
            ResourceLeakTracker<Object> t=fresh();
            Object initial=HEAD.get(t);
            CountDownLatch start=new CountDownLatch(1),ready=new CountDownLatch(5),done=new CountDownLatch(4);
            List<Future<?>> fs=new ArrayList<>();
            for(int w=0;w<4;w++) {
                String prefix="W"+w+"/";
                fs.add(POOL.submit(()->{
                    ready.countDown(); await(start);
                    try { for(int j=0;j<128;j++) t.record(prefix+j); }
                    finally { done.countDown(); }
                }));
            }
            Future<Integer> reader=POOL.submit(()->{
                ready.countDown(); await(start);
                int count=0;
                do {
                    Object h=HEAD.get(t);
                    int n=walk(h,initial,false);
                    check(walk(h,initial,false)==n,"old chain mutated");
                    count++;
                } while(done.getCount()!=0);
                return count;
            });
            await(ready); start.countDown(); join(fs);
            reads+=reader.get(15,TimeUnit.SECONDS);
            int n=walk(HEAD.get(t),initial,true);
            int dropped=DROPS.getInt(t);
            check(n+dropped==512,"lost publication");
            if(TARGET>512) check(n==512 && dropped==0,"unexpected replacement");
            kept+=n; lost+=dropped;
            check(t.close(OBJ),"close");
        }
        System.out.printf("writers rounds=%d calls=%d kept=%d dropped=%d doubleWalks=%d%n",rounds,rounds*512,kept,lost,reads);
    }
    static void terminal(ResourceLeakTracker<Object> t) throws Exception {
        Object h=HEAD.get(t);
        Throwable marker=t.getCloseStackTraceIfAny();
        check(CLOSE?h!=null && POS.getInt(h)==-2 && NEXT.get(h)==null && marker!=null:h==null && marker==null,"marker");
        t.record((ResourceLeakHint)()->{throw new AssertionError("hint after close");});
        check(!t.close(OBJ) && HEAD.get(t)==h && marker==t.getCloseStackTraceIfAny(),"reopened");
    }
    static void closeRace(int rounds) throws Exception {
        for(int i=0;i<rounds;i++) {
            ResourceLeakTracker<Object> t=fresh();
            CountDownLatch start=new CountDownLatch(1),ready=new CountDownLatch(6);
            AtomicInteger wins=new AtomicInteger();
            List<Future<?>> fs=new ArrayList<>();
            for(int j=0;j<4;j++) fs.add(POOL.submit(()->{
                ready.countDown(); await(start);
                for(int a=0;a<16;a++) t.record();
            }));
            for(int j=0;j<2;j++) fs.add(POOL.submit(()->{
                ready.countDown(); await(start);
                if(t.close(OBJ)) wins.incrementAndGet();
            }));
            await(ready); start.countDown(); join(fs);
            check(wins.get()==1,"multiple closers"); terminal(t);
        }
        System.out.println("closeRace rounds="+rounds+" winners="+rounds);
    }
    static void forced(String scenario,int rounds) throws Exception {
        Method clear=LEAK.getDeclaredMethod("getReportAndClearRecords"); clear.setAccessible(true);
        int calls=0,thrown=0;
        for(int i=0;i<rounds;i++) {
            ResourceLeakTracker<Object> t=fresh();
            Object initial=HEAD.get(t);
            CountDownLatch inside=new CountDownLatch(1),resume=new CountDownLatch(1);
            AtomicInteger attempts=new AtomicInteger();
            ResourceLeakHint slow=()->{
                int n=attempts.incrementAndGet();
                if(n==1) { inside.countDown(); await(resume); }
                if(n==2 && scenario.equals("throws")) throw new IllegalArgumentException("retry");
                return "slow-"+n;
            };
            Future<?> f=POOL.submit(()->t.record(slow));
            await(inside);
            switch(scenario) {
                case "close": check(t.close(OBJ),"close before CAS"); break;
                case "clear": check(clear.invoke(t).toString().contains("Created at:"),"clear"); break;
                default: t.record("fast");
            }
            resume.countDown();
            boolean shouldThrow=ARM.equals("original") && scenario.equals("throws");
            try { f.get(10,TimeUnit.SECONDS); check(!shouldThrow,"missing retry exception"); }
            catch(ExecutionException e) {
                check(shouldThrow && e.getCause() instanceof IllegalArgumentException,"unexpected retry exception");
                thrown++;
            }
            calls+=attempts.get();
            if(scenario.equals("close")) { terminal(t); continue; }
            if(scenario.equals("clear")) {
                check(HEAD.get(t)==null,"cleared chain resurrected");
            } else {
                Object h=HEAD.get(t);
                if(!shouldThrow) {
                    check(hint(h).equals(ARM.equals("original")?"slow-2":"slow-1"),"hint snapshot");
                    check(POS.getInt(h)==2,"retry position");
                    h=NEXT.get(h);
                }
                check(hint(h).equals("fast") && NEXT.get(h)==initial,"overwrote winner");
            }
            check(t.close(OBJ),"final close");
        }
        int multiplier=ARM.equals("original") && (scenario.equals("update") || scenario.equals("throws"))?2:1;
        check(calls==rounds*multiplier,"callback count");
        System.out.printf("forced=%s rounds=%d slowCallbacks=%d exceptions=%d%n",scenario,rounds,calls,thrown);
    }
    static void basics() throws Exception {
        ResourceLeakTracker<Object> t=fresh();
        Object initial=HEAD.get(t);
        AtomicInteger n=new AtomicInteger();
        t.record((ResourceLeakHint)()->{n.incrementAndGet();return "static-test";});
        if(TARGET==0) check(n.get()==0 && HEAD.get(t)==initial,"disabled recording");
        else {
            check(n.get()==1 && t.toString().contains("static-test") && t.toString().contains("Created at:"),"report");
            Object before=HEAD.get(t);
            try { t.record((ResourceLeakHint)()->{throw new IllegalStateException();}); throw new AssertionError(); }
            catch(IllegalStateException expected) { check(HEAD.get(t)==before,"published incomplete"); }
        }
        check(t.close(OBJ),"basic close"); terminal(t);
    }
    public static void main(String[] args) throws Exception {
        try {
            check(ARM.equals(args[0]),"wrong classpath");
            ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.PARANOID);
            System.out.printf("arm=%s target=%d trackClose=%s%n",ARM,TARGET,CLOSE);
            basics();
            if(TARGET>0) {
                for(String s:new String[]{"update","throws","close","clear"}) forced(s,250);
                writers(200);
            }
            closeRace(1000);
            System.out.println("PASS");
        } finally { POOL.shutdownNow(); }
    }
}
