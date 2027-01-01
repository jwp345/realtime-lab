package lab.server;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Instant;

// Echo timestamps belong to one EventLoop. Publish the first stats interval separately.
final class AJ {
    private static final long[] times = new long[16384];
    private static int n;
    private static volatile long first, last;

    static void init() { now(); }
    private static long now() {
        Instant t = Instant.now();
        return t.getEpochSecond() * 1_000_000_000L + t.getNano();
    }
    static void enter() { times[n++] = now(); }
    static void leave() { times[n++] = now(); }
    static void tick(int tick) { if (tick == 500) first = now(); }
    static void tock(int tick) { if (tick == 500) last = now(); }
    static void save() throws IOException {
        try (var out = Files.newBufferedWriter(Path.of(System.getenv("AJ_DIR"), "echo"))) {
            out.write(first + " " + last + "\n");
            for (int i=0; i<n; i+=2) out.write(times[i] + " " + times[i+1] + "\n");
        }
        System.out.println("AJ_DONE");
    }
}
