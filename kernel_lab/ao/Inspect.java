package an;
import jdk.jfr.consumer.*;
import java.nio.file.*;
import java.time.*;
import java.util.*;

public class Inspect {
    static String method(RecordedMethod m) {
        return m==null?"?":m.getType().getName()+"."+m.getName();
    }
    static void scan(Path file, List<RecordedEvent> spans) throws Exception {
        try (RecordingFile f=new RecordingFile(file)) {
            while(f.hasMoreEvents()) {
                RecordedEvent r=f.readEvent();
                String type=r.getEventType().getName();
                if(spans==null) {
                    if(type.equals("lab.Close")) windows.add(r);
                    continue;
                }
                for(RecordedEvent w:spans) {
                    if (r.getStartTime().isBefore(w.getStartTime()) || r.getStartTime().isAfter(w.getEndTime())) continue;
                    long n=w.getLong("ordinal");
                    if(type.equals("jdk.Compilation")) {
                        RecordedMethod m=r.getValue("method");
                        System.out.println(n+" compile "+method(m)+m.getDescriptor()+" level="+r.getShort("compileLevel"));
                        continue;
                    }
                    if(r.getThread()==null || r.getThread().getJavaThreadId()!=w.getThread().getJavaThreadId()) continue;
                    if(type.equals("jdk.ClassLoad")) System.out.println(n+" load "+r.getClass("loadedClass").getName());
                    if(type.startsWith("jdk.ObjectAllocation")) {
                        long b=r.getLong("allocationSize");
                        sums.merge(n,b,Long::sum);
                        StringBuilder s=new StringBuilder();
                        if(r.getStackTrace()!=null) for(RecordedFrame frame:r.getStackTrace().getFrames()) {
                            if(s.length()>480) break;
                            s.append(method(frame.getMethod())).append(":").append(frame.getLineNumber()).append(" ");
                        }
                        String key=n+" "+b+" "+r.getClass("objectClass").getName()+" "+s.toString().trim();
                        counts.merge(key,1,Integer::sum);
                    } else if(type.equals("jdk.Deoptimization")) System.out.println(n+" "+r);
                }
            }
        }
    }
    static List<RecordedEvent> windows=new ArrayList<>();
    static Map<String,Integer> counts=new LinkedHashMap<>();
    static Map<Long,Long> sums=new TreeMap<>();
    public static void main(String[] args) throws Exception {
        Path p=Path.of(args[0]);
        scan(p,null);
        scan(p,windows);
        for(RecordedEvent w:windows) {
            long n=w.getLong("ordinal");
            System.out.printf("close=%d mx=%d predicted=%d events=%d ns=%d%n",n,w.getLong("cost"),w.getLong("predicted"),sums.getOrDefault(n,0L),w.getDuration().toNanos());
        }
        counts.forEach((k,v)->System.out.println(v+" x "+k));
    }
}
