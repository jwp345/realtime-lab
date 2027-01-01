import io.netty.microbench.util.ResourceLeakDetectorBenchmark;
import io.netty.util.ResourceLeak;
import io.netty.util.ResourceLeakDetector;

@SuppressWarnings("deprecation")
public final class BenchmarkCheck {
    static int check(ResourceLeakDetectorBenchmark bench) {
        int count = 0;
        for (int i = 0; i < 131072; i++) {
            ResourceLeak leak = (ResourceLeak) bench.open();
            if (leak != null) {
                count++;
                if (!leak.close()) throw new AssertionError();
            }
        }
        System.out.println(ResourceLeakDetector.getLevel() + " non-null " + count + "/131072");
        return count;
    }

    public static void main(String[] args) {
        System.out.println("before benchmark initialization: " + ResourceLeakDetector.getLevel());
        ResourceLeakDetectorBenchmark bench = new ResourceLeakDetectorBenchmark();
        bench.setup();
        ResourceLeakDetector.Level saved = ResourceLeakDetector.getLevel();
        try {
            if (saved != ResourceLeakDetector.Level.DISABLED || check(bench) != 0)
                throw new AssertionError();
            ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.SIMPLE);
            if (check(bench) == 0) throw new AssertionError();
        } finally {
            ResourceLeakDetector.setLevel(saved);
        }
    }
}
