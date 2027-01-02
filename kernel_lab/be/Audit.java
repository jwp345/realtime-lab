package lab;
import java.util.concurrent.ConcurrentLinkedQueue;

public final class Audit {
    static final ConcurrentLinkedQueue<long[]> rows = new ConcurrentLinkedQueue<>();
    static final ThreadLocal<long[]> local = ThreadLocal.withInitial(() -> {
        long[] a = new long[5];
        rows.add(a);
        return a;
    });
    static volatile boolean active;
    public static void done(int failed, boolean published) {
        if (!active) return;
        long[] a = local.get();
        a[0]++;
        if (published) a[1]++;
        a[2]+=failed;
        if (failed>0) a[3]++;
        a[4]=Math.max(a[4],failed);
    }
    static void report() {
        long[] sum=new long[5];
        for (long[] a:rows) {
            for(int i=0;i<4;i++) sum[i]+=a[i];
            sum[4]=Math.max(sum[4],a[4]);
        }
        for(long v:sum) System.out.print(","+v);
    }
}
