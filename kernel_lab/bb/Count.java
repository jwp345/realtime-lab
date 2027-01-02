package lab;

import java.util.concurrent.ConcurrentLinkedQueue;

public final class Count {
    static final ConcurrentLinkedQueue<long[]> stats=new ConcurrentLinkedQueue<>();
    static final ThreadLocal<long[]> local=ThreadLocal.withInitial(()->{
        long[] a=new long[5]; stats.add(a); return a;
    });
    static volatile boolean active;
    public static void done(int r) {
        if(!active) return;
        long[] a=local.get();
        a[0]++;
        a[1]+=r;
        if(r>0) a[2]++;
        if(r>=8) a[3]++;
        a[4]=Math.max(a[4],r);
    }
    static void report() {
        long[] sum=new long[5];
        for(long[] a:stats) {
            for(int i=0;i<4;i++) sum[i]+=a[i];
            sum[4]=Math.max(sum[4],a[4]);
        }
        for(long x:sum) System.out.print(","+x);
    }
}
