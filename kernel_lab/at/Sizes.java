package lab;

import java.lang.instrument.Instrumentation;
import java.lang.reflect.Field;
import io.netty.util.ResourceLeakDetector;
import io.netty.util.ResourceLeakTracker;

public final class Sizes {
    private static Instrumentation inst;
    public static void premain(String ignored, Instrumentation agent) { inst = agent; }

    private static Object read(Object obj, String name) throws Exception {
        Field f = obj.getClass().getDeclaredField(name);
        f.setAccessible(true);
        return f.get(obj);
    }

    public static void main(String[] args) throws Exception {
        Object obj = new Object();
        ResourceLeakTracker<Object> tracker = new ResourceLeakDetector<>(Object.class, 1).track(obj);
        tracker.record();
        Object node = read(tracker, "head");
        Object trace = node instanceof Throwable ? node : read(node, "snapshot");
        System.out.printf("%s tracker=%d trace=%d separateLink=%d%n", args[0],
            inst.getObjectSize(tracker), inst.getObjectSize(trace),
            node == trace ? 0 : inst.getObjectSize(node));
        if (!tracker.close(obj)) throw new AssertionError();
    }
}
