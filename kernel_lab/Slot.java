package lab.server;

import java.time.Instant;

// One state per worker. Retain classes, never payloads or ByteBuf references.
public final class Slot {
    private static final String mode = System.getProperty("aj.sample","natural");
    private static final ThreadLocal<Slot> current = ThreadLocal.withInitial(Slot::new);
    private final long[] starts = new long[8192], ends = new long[8192];
    private final Class<?>[] types = new Class<?>[8192];
    private int n;
    private boolean allocating;
    private static long now() {
        Instant t=Instant.now();
        return t.getEpochSecond()*1_000_000_000L+t.getNano();
    }
    public static void before() {
        Slot s=current.get();
        s.allocating=true;
        s.starts[s.n]=now();
    }
    public static void after() {
        Slot s=current.get();
        s.ends[s.n]=now();
        s.allocating=false;
    }
    public static void message(Object msg) {
        Slot s=current.get();
        s.types[s.n++]=msg.getClass();
    }
    public static boolean force() {
        Slot s=current.get();
        if (!s.allocating || s.n==0) return false;
        int i=s.n+1;
        if (mode.equals("early")) return i==100 || i==523 || i==923;
        if (mode.equals("late")) return i==923 || i==1323;
        return mode.equals("pair") && (i==523 || i==923);
    }
    static String suffix(int row) {
        Slot s=current.get();
        return " "+s.starts[row]+" "+s.ends[row]+" "+s.types[row].getName();
    }
}
