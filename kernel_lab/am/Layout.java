package lab;

import io.netty.util.ResourceLeakDetector;
import io.netty.util.ResourceLeakTracker;
import java.util.concurrent.ConcurrentHashMap;
import java.util.Set;
import org.openjdk.jol.info.ClassLayout;
import org.openjdk.jol.vm.VM;
import static lab.Depth.field;

public class Layout {
    private static java.lang.instrument.Instrumentation agent;

    public static void premain(String args, java.lang.instrument.Instrumentation instrumentation) {
        agent = instrumentation;
    }

    static final Object obj = new Object();
    static final ResourceLeakDetector<Object> detector = new ResourceLeakDetector<>(Object.class, 128);

    static long show(String label, Object o, boolean verbose) {
        ClassLayout layout = ClassLayout.parseInstance(o);
        long actual = agent.getObjectSize(o);
        if (layout.instanceSize() != actual) throw new AssertionError(label + " " + actual);
        if (verbose) System.out.println(ClassLayout.parseClass(o.getClass()).toPrintable());
        System.out.printf("%s %s %d%n", label, o.getClass().getName(), layout.instanceSize());
        return layout.instanceSize();
    }

    static long trace(String label, Object t, boolean verbose) throws Exception {
        Object r = field(t.getClass(), "head").get(t);
        int depth = field(Throwable.class, "depth").getInt(r);
        long bytes = show(label, r, verbose);
        Object[] a = (Object[]) field(Throwable.class, "backtrace").get(r);
        int chunks = 0;
        while (a != null) {
            chunks++;
            bytes += show("chunk", a, false);
            for (int i = 0; i < 4; i++)
                bytes += show("slot" + i + "[" + java.lang.reflect.Array.getLength(a[i]) + "]", a[i], false);
            if (a[4] != null || a[6] != null) throw new AssertionError();
            a = (Object[]) a[5];
        }
        System.out.printf("%s depth=%d chunks=%d bytes=%d%n", label, depth, chunks, bytes);
        return bytes;
    }

    static void inspect(int n, boolean verbose) throws Exception {
        if (n > 0) { inspect(n - 1, verbose); return; }
        ResourceLeakTracker<Object> t = detector.track(obj);
        long sum = show("tracker", t, verbose);
        Object set = field(ResourceLeakDetector.class, "allLeaks").get(detector);
        Object map = field(ConcurrentHashMap.KeySetView.class.getSuperclass(), "map").get(set);
        Object[] table = (Object[]) field(ConcurrentHashMap.class, "table").get(map);
        Object node = java.util.Arrays.stream(table).filter(java.util.Objects::nonNull).findFirst().orElseThrow();
        if (field(node.getClass(), "key").get(node) != t) throw new AssertionError();
        sum += show("entry", node, verbose);
        sum += trace("start", t, verbose);
        if (!t.close(obj) || !((Set<?>) set).isEmpty()) throw new AssertionError();
        sum += trace("end", t, false);
        System.out.println("total=" + sum);
    }

    public static void main(String[] args) throws Exception {
        System.out.println(VM.current().details());
        ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.PARANOID);
        inspect(0, true);
        inspect(32, false);
        inspect(128, false);
        System.out.println("Instrumentation.getObjectSize matched all JOL sizes");
    }
}
