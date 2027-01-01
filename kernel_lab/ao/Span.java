package an;
import jdk.jfr.*;
import java.nio.file.*;

@Name("lab.Close") @StackTrace(false)
public class Span extends Event {
    long ordinal, cost, predicted;
    static final Span e = new Span();
    static final Recording recording = new Recording();
    static void start() {
        recording.enable(Span.class);
        if (!Boolean.getBoolean("skipLoad")) recording.enable("jdk.ClassLoad").withStackTrace();
        recording.enable("jdk.Compilation").withThreshold(java.time.Duration.ZERO);
        recording.enable("jdk.Deoptimization").withStackTrace();
        recording.enable("jdk.ObjectAllocationOutsideTLAB").withStackTrace();
        recording.enable("jdk.ObjectAllocationInNewTLAB").withStackTrace();
        recording.start();
    }
    static void stop() throws Exception {
        recording.stop();
        recording.dump(Path.of(System.getProperty("dest")));
        recording.close();
    }
    static void save(long n,long b,long p) {
        if(n==1001 || n==1002 || b!=p) {
            e.ordinal=n; e.cost=b; e.predicted=p;
            e.commit();
        }
    }
}
