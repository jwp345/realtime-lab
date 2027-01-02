package lab;

import io.netty.buffer.ByteBuf;
import java.io.*;
import java.util.*;
import java.util.concurrent.ConcurrentLinkedQueue;

public final class Progress {
    static final Object MARK = new Object();
    static final Set<Object> roots = Collections.newSetFromMap(new IdentityHashMap<>());
    static final Queue<Progress> workers = new ConcurrentLinkedQueue<>();
    static final ThreadLocal<Progress> local = ThreadLocal.withInitial(() -> {
        Progress p = new Progress();
        workers.add(p);
        return p;
    });
    static final String mode = System.getProperty("mode");
    static final boolean timed = mode.equals("timed");
    static volatile boolean active;
    final String name = Thread.currentThread().getName();
    final int[] retries = new int[240000];
    final long[] starts = timed ? new long[retries.length] : null;
    final long[] ends = timed ? new long[retries.length] : null;
    int n;

    static void select(ByteBuf[] buffers) {
        for (ByteBuf b : buffers) b.touch(MARK);
        if (!mode.equals("stock") && roots.size()!=buffers.length) throw new AssertionError("selection");
    }

    public static void done(Object tracker, Object hint, int failures, long begin, long end) {
        if (hint==MARK) {
            roots.add(tracker); // registration on main must not create a worker
            return;
        }
        if (!roots.contains(tracker)) return;
        Progress p = local.get(); // allocate during warmup
        if (!active) return;
        int i = p.n++;
        p.retries[i] = failures;
        if (timed) {
            p.starts[i] = begin;
            p.ends[i] = end;
        }
    }

    // Number of sorted entries strictly less than t.
    int before(long[] a, long t) {
        int lo=0, hi=n;
        while (lo<hi) {
            int m=(lo+hi)>>>1;
            if (a[m]<t) lo=m+1; else hi=m;
        }
        return lo;
    }

    int peers(int i) {
        int total=0;
        for (Progress p : workers) if (p!=this) {
            int first=p.before(p.starts,starts[i]+1);
            int end=p.before(p.ends,ends[i]);
            total+=Math.max(0,end-first);
        }
        return total;
    }

    static long q(long[] sorted, int perMil) {
        return sorted[(sorted.length*perMil+999)/1000-1];
    }

    static void report(String[] args, long elapsed) throws IOException {
        if (mode.equals("stock")) return;
        if (workers.size()!=4) throw new AssertionError("workers "+workers.size());
        long from=Long.MIN_VALUE, to=Long.MAX_VALUE;
        for (Progress p : workers) {
            if (p.n!=6*Integer.parseInt(args[4])) throw new AssertionError("calls "+p.n);
            if (timed) {
                from=Math.max(from,p.starts[0]);
                to=Math.min(to,p.ends[p.n-1]);
                for (int i=0;i<p.n;i++)
                    if (p.ends[i]<p.starts[i] || (i>0 && p.starts[i]<p.ends[i-1])) throw new AssertionError();
            }
        }
        if (from>=to) throw new AssertionError("overlap");
        try (PrintWriter out=new PrintWriter(new FileWriter("workers.csv",true))) {
            for (Progress p : workers) {
                int hit=0, eight=0, hundred=0, worst=0, slow=0, most=0, peak=0, min=-1;
                long failures=0;
                long[] ns=new long[p.n];
                for (int i=0;i<p.n;i++) {
                    int r=p.retries[i];
                    if (r>0) hit++;
                    if (r>=8) eight++;
                    if (r>=100) hundred++;
                    failures+=r;
                    if (r>p.retries[worst]) worst=i;
                    if (timed) {
                        ns[i]=p.ends[i]-p.starts[i];
                        if (ns[i]>ns[slow]) slow=i;
                        int peers=p.peers(i);
                        if (peers>peak) { peak=peers; most=i; }
                    }
                }
                int common=0;
                if (timed) {
                    common=p.before(p.ends,to+1)-p.before(p.ends,from);
                    for (long t=from;t+10000000<=to;t+=10000000) {
                        int c=p.before(p.ends,t+10000000)-p.before(p.ends,t);
                        if (min<0 || c<min) min=c;
                    }
                }
                out.printf("%s,%s,%s,%s,%d,%d,%d,%d,%d,%d",args[5],args[6],args[2],p.name,
                           p.n,hit,failures,eight,hundred,p.retries[worst]);
                if (timed) {
                    out.printf(",%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d",ns[worst],p.peers(worst),
                        ns[slow],p.retries[slow],p.peers(slow),peak,p.retries[most],ns[most],
                        to-from,common,min,elapsed);
                    Arrays.sort(ns);
                    out.printf(",%d,%d,%d",q(ns,500),q(ns,990),q(ns,999));
                }
                out.println();
            }
            if (out.checkError()) throw new IOException();
        }
    }
}
