package lab;

import io.netty.util.ResourceLeakDetector;
import io.netty.util.ResourceLeakHint;
import io.netty.util.ResourceLeakTracker;
import org.openjdk.jmh.annotations.*;

@State(Scope.Benchmark)
public class RecordBench {
    private static final Object OBJ = new Object();
    private static final ResourceLeakDetector<Object> DETECTOR = new ResourceLeakDetector<>(Object.class, 1);
    private static final ResourceLeakHint HINT = () -> "constant";
    private ResourceLeakTracker<Object> shared;

    @Setup(Level.Iteration)
    public void setup() {
        if (ResourceLeakDetector.getLevel()!=ResourceLeakDetector.Level.PARANOID) throw new AssertionError();
        shared=DETECTOR.track(OBJ);
    }
    @TearDown(Level.Iteration)
    public void finish() {
        if (!shared.close(OBJ)) throw new AssertionError();
    }
    @State(Scope.Thread)
    public static class Own {
        ResourceLeakTracker<Object> t;
        @Setup(Level.Iteration)
        public void setup() { t=DETECTOR.track(OBJ); }
        @TearDown(Level.Iteration)
        public void finish() { if (!t.close(OBJ)) throw new AssertionError(); }
    }
    @Benchmark public void isolated(Own w) { w.t.record(); }
    @Benchmark public void shared() { shared.record(); }
    @Benchmark public void hinted() { shared.record(HINT); }
    @Benchmark public void deep() { recurse(32); }
    @CompilerControl(CompilerControl.Mode.DONT_INLINE)
    private void recurse(int d) {
        if (d==0) shared.record(); else recurse(d-1);
    }
    @Benchmark public boolean lifecycle() {
        ResourceLeakTracker<Object> t=DETECTOR.track(OBJ);
        t.record();
        return t.close(OBJ);
    }
}
