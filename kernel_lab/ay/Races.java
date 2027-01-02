package lab;

import io.netty.util.ResourceLeakDetector;
import io.netty.util.ResourceLeakHint;
import io.netty.util.ResourceLeakTracker;
import java.lang.invoke.*;
import org.openjdk.jcstress.annotations.*;
import org.openjdk.jcstress.infra.results.*;
import static org.openjdk.jcstress.annotations.Expect.*;

public class Races {
    static final class Fixture {
        static final VarHandle HEAD, POS, NEXT, HINT, DROPS;
        static final MethodHandle CLEAR;
        static final ResourceLeakDetector<Object> DETECTOR = new ResourceLeakDetector<>(Object.class, 1);
        static {
            try {
                ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.PARANOID);
                Class<?> leak = Class.forName("io.netty.util.ResourceLeakDetector$DefaultResourceLeak");
                Class<?> node = Class.forName("io.netty.util.ResourceLeakDetector$TraceRecord");
                var l = MethodHandles.privateLookupIn(leak, MethodHandles.lookup());
                var n = MethodHandles.privateLookupIn(node, MethodHandles.lookup());
                HEAD = l.findVarHandle(leak, "head", node);
                DROPS = l.findVarHandle(leak, "droppedRecords", int.class);
                NEXT = n.findVarHandle(node, "next", node);
                POS = n.findVarHandle(node, "pos", int.class);
                HINT = n.findVarHandle(node, "hintString", String.class);
                CLEAR = l.findVirtual(leak, "getReportAndClearRecords", MethodType.methodType(String.class));
            } catch (ReflectiveOperationException e) { throw new ExceptionInInitializerError(e); }
        }
        final Object obj = new Object();
        final ResourceLeakTracker<Object> t = DETECTOR.track(obj);
        final Object initial = head();
        Object head() { return HEAD.getVolatile(t); }
        static int pos(Object n) { return (int) POS.get(n); }
        static Object next(Object n) { return NEXT.get(n); }
        static String hint(Object n) { return (String) HINT.get(n); }
        boolean close() { return t.close(obj); }
        String clear() {
            try { return (String) CLEAR.invoke(t); }
            catch (Throwable e) { throw new AssertionError(e); }
        }
        boolean node(Object h, int p, Object link, String name) {
            return h != null && pos(h)==p && next(h)==link && name.equals(hint(h));
        }
        int view(Object h) {
            if (h==initial) return 0;
            if (node(h,1,initial,"I")) return 1;
            if (h!=null && node(h,2,next(h),"B") && node(next(h),1,initial,"I")) return 2;
            return -1;
        }
        int attempt;
        void force() {
            t.record((ResourceLeakHint) () -> {
                if (++attempt==1) {
                    t.record("I"); // invalidates the outer CAS before its first attempt
                    return "A";
                }
                return "B";
            });
        }
    }

    @JCStressTest @State
    @Outcome(id="0", expect=ACCEPTABLE, desc="Creation only")
    @Outcome(id="1", expect=ACCEPTABLE, desc="Published, all ordinary fields visible")
    @Outcome(expect=FORBIDDEN, desc="Partial publication")
    public static class Publish {
        final Fixture f=new Fixture();
        @Actor public void writer() { f.t.record("I"); }
        @Actor public void reader(I_Result r) { r.r1=f.view(f.head()); }
        @Arbiter public void finish(I_Result r) {
            if (f.view(f.head())!=1 || !f.close()) r.r1=-2;
        }
    }

    @JCStressTest @State
    @Outcome(id={"0, 2","1, 2","2, 2"}, expect=ACCEPTABLE, desc="Stable snapshot and successful retry")
    @Outcome(expect=FORBIDDEN, desc="Stale A, broken link, wrong position, mutation or bad callback count")
    public static class Retry {
        final Fixture f=new Fixture();
        @Actor public void writer() { f.force(); }
        @Actor public void reader(II_Result r) {
            Object h=f.head();
            r.r1=f.view(h);
            if (f.view(h)!=r.r1) r.r1=-3;
        }
        @Arbiter public void finish(II_Result r) {
            r.r2=f.attempt==2 ? f.view(f.head()) : -2;
            if(!f.close()) r.r2=-4;
        }
    }

    @JCStressTest @State
    @Outcome(id={"1, 1, 1","1, 1, 2","2, 1, 1","1, 2, 2"}, expect=ACCEPTABLE,
             desc="Winner made one attempt, loser may retry once; last writer is 1 or 2")
    @Outcome(expect=FORBIDDEN, desc="Lost winner or wrong last hint")
    public static class Writers {
        final Fixture f=new Fixture();
        int a,b;
        @Actor public void one(III_Result r) {
            f.t.record((ResourceLeakHint) () -> ++a==1?"a":"A");
            r.r1=a;
        }
        @Actor public void two(III_Result r) {
            f.t.record((ResourceLeakHint) () -> ++b==1?"b":"B");
            r.r2=b;
        }
        @Arbiter public void finish(III_Result r) {
            Object h=f.head(), p=Fixture.next(h);
            if(f.node(h,2,p,a==1?"a":"A") && f.node(p,1,f.initial,"b")) r.r3=1;
            if(f.node(h,2,p,b==1?"b":"B") && f.node(p,1,f.initial,"a")) r.r3=2;
            if(!f.close()) r.r3=-1;
        }
    }

    @JCStressTest @State
    @Outcome(id={"0, 2","1, 2","2, 2"}, expect=ACCEPTABLE, desc="Old or complete no-hint chain")
    @Outcome(expect=FORBIDDEN, desc="Incomplete or changed chain")
    public static class Plain {
        final Fixture f=new Fixture();
        int inspect(Object h) {
            if(h==f.initial) return 0;
            if(h==null) return -1;
            int p=Fixture.pos(h);
            if(p<1 || p>2) return -1;
            for(int k=p;k>0;k--) {
                if(h==null || Fixture.pos(h)!=k || Fixture.hint(h)!=null) return -1;
                h=Fixture.next(h);
            }
            return h==f.initial?p:-1;
        }
        @Actor public void one() { f.t.record(); }
        @Actor public void two() { f.t.record(); }
        @Actor public void reader(II_Result r) {
            Object h=f.head();
            r.r1=inspect(h);
            if(inspect(h)!=r.r1) r.r1=-2;
        }
        @Arbiter public void finish(II_Result r) {
            r.r2=inspect(f.head());
            if(!f.close()) r.r2=-3;
        }
    }

    @JCStressTest @State
    @Outcome(id={"1, 0, 1","0, 1, 1"}, expect=ACCEPTABLE, desc="One close, stable terminal state")
    @Outcome(expect=FORBIDDEN, desc="Bad marker or resurrection")
    public static class Close {
        final Fixture f=new Fixture();
        @Actor public void write() { f.force(); }
        @Actor public void first(III_Result r) { r.r1=f.close()?1:0; }
        @Actor public void second(III_Result r) { r.r2=f.close()?1:0; }
        @Arbiter public void finish(III_Result r) {
            Object h=f.head();
            boolean mark=Boolean.parseBoolean(System.getProperty("io.netty.leakDetection.trackClose","true"));
            boolean ok=mark ? h!=null && Fixture.pos(h)==-2 && Fixture.next(h)==null &&
                    Fixture.hint(h)==null && h==f.t.getCloseStackTraceIfAny() : h==null && f.t.getCloseStackTraceIfAny()==null;
            f.t.record();
            r.r3=ok && h==f.head() && !f.close()?1:-1;
        }
    }

    @JCStressTest @State
    @Outcome(id={"0, 1","1, 1","2, 1"}, expect=ACCEPTABLE, desc="Consistent prefix removed, head stays null")
    @Outcome(expect=FORBIDDEN, desc="Malformed report or resurrection")
    public static class Report {
        final Fixture f=new Fixture();
        @Actor public void write() { f.force(); }
        @Actor public void report(II_Result r) {
            String s=f.clear();
            int i=s.indexOf("Hint: I"), b=s.indexOf("Hint: B");
            r.r1=!s.contains("Created at:") || s.contains("Hint: A") ? -1 :
                 b>=0 ? (i>b?2:-1) : i>=0?1:0;
        }
        @Arbiter public void finish(II_Result r) {
            f.t.record();
            r.r2=f.head()==null && f.clear().isEmpty() && f.close()?1:-1;
        }
    }

    @JCStressTest @State
    @Outcome(id={"4, 2","5, 1","6, 0"}, expect=ACCEPTABLE, desc="Every record accounted for")
    @Outcome(expect=FORBIDDEN, desc="Broken chain or bad droppedRecords")
    public static class Replace {
        final Fixture f=new Fixture();
        @Actor public void one() { f.t.record("a"); f.t.record("b"); f.t.record("c"); }
        @Actor public void two() { f.t.record("d"); f.t.record("e"); f.t.record("f"); }
        @Arbiter public void finish(II_Result r) {
            Object h=f.head();
            int p=Fixture.pos(h), seen=0;
            r.r1=p; r.r2=(int)Fixture.DROPS.getVolatile(f.t);
            if(p>6 || p<4) r.r1=-1;
            else for(int j=p;j>0;j--) {
                if(h==null || Fixture.hint(h)==null || Fixture.pos(h)!=j) {r.r1=-1; break;}
                int k="abcdef".indexOf(Fixture.hint(h));
                if(k<0 || (seen & (1<<k))!=0) r.r1=-1;
                seen|=1<<k;
                h=Fixture.next(h);
            }
            if(h!=f.initial || !f.close()) r.r1=-1;
        }
    }
}
