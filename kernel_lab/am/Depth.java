package lab;

import io.netty.util.ResourceLeakDetector;
import io.netty.util.ResourceLeakTracker;
import org.openjdk.jmh.annotations.*;
import java.lang.reflect.Field;

@State(Scope.Thread)
public class Depth {
    @Param({"0","31","32","33","34","63","64","65","66","96","97","98","128","129","130"})
    public int target;
    private final Object obj = new Object();
    private final ResourceLeakDetector<Object> detector = new ResourceLeakDetector<>(Object.class, 128);
    private int extra, checks;
    private Field head, depth;

    static Field field(Class<?> c, String name) throws Exception {
        Field f = c.getDeclaredField(name);
        f.setAccessible(true);
        return f;
    }

    @Setup
    public void setup() throws Exception {
        ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.PARANOID);
        head = field(Class.forName("io.netty.util.ResourceLeakDetector$DefaultResourceLeak"), "head");
        depth = field(Throwable.class, "depth");
    }

    @Benchmark
    public boolean lifecycle() throws Exception {
        return call(extra);
    }

    @CompilerControl(CompilerControl.Mode.DONT_INLINE)
    private boolean call(int n) throws Exception {
        if (n > 0) return call(n - 1);
        ResourceLeakTracker<Object> t = detector.track(obj);
        int start = checks < 2 ? depth.getInt(head.get(t)) : 0;
        boolean closed = t.close(obj);
        if (checks < 2) {
            int end = depth.getInt(head.get(t));
            if (++checks == 1) {
                if (target > 0) extra = target - start;
                if (extra < 0) throw new AssertionError(start);
            } else {
                if (target > 0 && target != start) throw new AssertionError(start);
                System.out.printf("DEPTH target=%d extra=%d start=%d end=%d%n", target, extra, start, end);
            }
        }
        return closed;
    }
}
