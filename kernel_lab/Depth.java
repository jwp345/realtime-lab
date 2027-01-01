package lab.server;

import java.time.Instant;

// Only the echo EventLoop, identified by the first warmup callback, writes the array.
public final class Depth {
    private static volatile Thread owner;
    static final long[] samples = new long[6*8192];
    static int pos;

    public static void mark(int index) {
        if (Thread.currentThread() == owner) {
            Instant t = Instant.now();
            samples[pos+index] = t.getEpochSecond()*1_000_000_000L + t.getNano();
        }
    }
    static void finish() {
        if (owner == null) owner = Thread.currentThread();
        pos += 6;
    }
    static String suffix(int row) {
        StringBuilder s = new StringBuilder();
        for (int j=0; j<6; j++) s.append(' ').append(samples[row*6+j]);
        return s.toString();
    }
}
