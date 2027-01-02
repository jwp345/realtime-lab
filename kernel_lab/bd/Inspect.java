import java.nio.file.*;
import jdk.jfr.consumer.*;

public final class Inspect {
    public static void main(String[] args) throws Exception {
        try(var file=new RecordingFile(Path.of(args[0]))) {
            while(file.hasMoreEvents()) {
                var e=file.readEvent();
                String type=e.getEventType().getName();
                if (!type.equals("jdk.ExecutionSample") && !type.equals("jdk.ObjectAllocationSample")
                        && !type.equals("jdk.NativeMethodSample")) continue;
                var stack=e.getStackTrace();
                StringBuilder b=new StringBuilder();
                if(stack!=null) for(var f:stack.getFrames()) {
                    var m=f.getMethod();
                    b.append(m.getType().getName()).append('.').append(m.getName()).append(';');
                }
                String cl=e.hasField("objectClass")?e.getClass("objectClass").getName():"-";
                System.out.println(type+" "+cl+" "+(e.hasField("weight")?e.getLong("weight"):1)+" "+b);
            }
        }
    }
}
