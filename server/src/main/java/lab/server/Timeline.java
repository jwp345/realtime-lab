package lab.server;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Instant;

// 03-P. One bulk writer and one echo writer. Publish only completed spans.
final class Timeline {
    private final long[] read = new long[8192], begin = new long[24000], end = new long[24000];
    private final String[] names = new String[begin.length];
    private final int[] ticks = new int[begin.length];
    private int count;
    private volatile int completed;

    private static long now() {
        Instant t = Instant.now();
        return t.getEpochSecond() * 1_000_000_000L + t.getNano();
    }

    void thread(String which) {
        try {
            now();
            var tid = Files.readSymbolicLink(Path.of("/proc/thread-self")).getFileName();
            if (which.equals("echo")) Thread.currentThread().setName("rtEcho" + tid);
            System.out.println(which + " " + tid);
        } catch (IOException ex) {
            throw new IllegalStateException(ex);
        }
    }

    void echo() { read[count++] = now(); }
    void start(String name) {
        names[completed] = name;
        begin[completed] = now();
    }
    void stop() {
        end[completed] = now();
        completed++;
    }
    void next(String name) { stop(); start(name); }
    void stats(int tick) {
        next("stats");
        ticks[completed] = tick;
    }

    void save() throws IOException {
        Path dir = Path.of(System.getenv("LAB_TIMELINE"));
        int n = completed;
        try (var out = Files.newBufferedWriter(dir.resolve("server"))) {
            for (int i = 0; i < count; i++) out.write("echo " + read[i] + "\n");
            for (int i = 0; i < n; i++) {
                String label = ticks[i] == 0 ? names[i] : names[i] + ticks[i];
                out.write(label + " " + begin[i] + " " + end[i] + "\n");
            }
        }
        System.out.println("SAVED");
    }
}
