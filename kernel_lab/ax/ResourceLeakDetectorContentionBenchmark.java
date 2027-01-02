package io.netty.microbench.util;

import io.netty.util.ResourceLeakDetector;
import io.netty.util.ResourceLeakHint;
import io.netty.util.ResourceLeakTracker;
import io.netty.util.concurrent.FastThreadLocalThread;
import org.openjdk.jmh.annotations.Benchmark;
import org.openjdk.jmh.annotations.Level;
import org.openjdk.jmh.annotations.Scope;
import org.openjdk.jmh.annotations.Setup;
import org.openjdk.jmh.annotations.State;
import org.openjdk.jmh.annotations.TearDown;

public class ResourceLeakDetectorContentionBenchmark extends AbstractMicrobenchmark {
    private static final ResourceLeakHint HINT = () -> "BenchmarkHint";

    @State(Scope.Benchmark)
    public static class Tracking extends AbstractMicrobenchmark {
        final Object target = new Object();
        final ResourceLeakDetector<Object> detector = new ResourceLeakDetector<>(Object.class, 1);
        ResourceLeakDetector.Level saved;

        @Setup(Level.Trial)
        public void start() {
            saved = ResourceLeakDetector.getLevel();
            ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.PARANOID);
        }

        @TearDown(Level.Trial)
        public void stop() {
            ResourceLeakDetector.setLevel(saved);
        }
    }

    @State(Scope.Thread)
    public static class Slot {
        ResourceLeakTracker<Object> tracker;
        Object target;

        @Setup(Level.Iteration)
        public void bind(Tracking tracking) {
            if (!(Thread.currentThread() instanceof FastThreadLocalThread)) {
                throw new AssertionError("Expected Netty harness");
            }
            target = tracking.target;
            tracker = tracking.detector.track(target);
            if (tracker == null) {
                throw new AssertionError("Tracking disabled");
            }
        }

        @TearDown(Level.Iteration)
        public void release() {
            if (!tracker.close(target)) {
                throw new AssertionError("Unexpected close");
            }
        }
    }

    @State(Scope.Thread)
    public static class Isolated extends Slot { }

    @State(Scope.Benchmark)
    public static class Shared extends Slot { }

    @Benchmark
    public void isolated(Isolated slot) {
        slot.tracker.record();
    }

    @Benchmark
    public void shared(Shared slot) {
        slot.tracker.record();
    }

    @Benchmark
    public void hinted(Shared slot) {
        slot.tracker.record(HINT);
    }
}
