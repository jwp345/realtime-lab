package lab;

import io.netty.buffer.*;
import io.netty.util.*;
import java.util.*;
import java.util.concurrent.*;

public class Views extends Thread implements ResourceLeakHint {
    final ByteBuf view;
    final CountDownLatch ready,start;
    final int n;
    long callbacks,bytes,elapsed;
    Throwable error;
    Views(ByteBuf v,CountDownLatch r,CountDownLatch s,int count) {
        view=v; ready=r; start=s; n=count;
    }
    public String toHintString() { callbacks++; return "same"; }
    public void run() {
        try {
            ThreadLocalRandom.current().nextInt();
            Race.MX.getCurrentThreadAllocatedBytes();
            ready.countDown(); start.await();
            long t=System.nanoTime();
            long a=Race.MX.getCurrentThreadAllocatedBytes();
            for(int i=0;i<n;i++) view.touch(this);
            bytes=Race.MX.getCurrentThreadAllocatedBytes()-a;
            elapsed=System.nanoTime()-t;
        } catch(Throwable e) { error=e; }
    }
    static void trial(String mode,int count,boolean emit) throws Exception {
        ByteBuf root=PooledByteBufAllocator.DEFAULT.directBuffer(256,256).writeByte(1);
        Views[] group=new Views[4];
        CountDownLatch ready=new CountDownLatch(4),start=new CountDownLatch(1);
        Set<Object> ids=Collections.newSetFromMap(new IdentityHashMap<>());
        for(int i=0;i<4;i++) {
            ByteBuf v=switch(mode) {
                case "retain" -> root.retain();
                case "duplicate" -> root.duplicate().retain();
                case "retainedDuplicate" -> root.retainedDuplicate();
                default -> throw new AssertionError();
            };
            if (v.memoryAddress()!=root.memoryAddress()) throw new AssertionError("backing changed");
            Object tracker=Race.field(v.getClass().getSuperclass(),"leak").get(v);
            ids.add(Objects.requireNonNull(tracker));
            group[i]=new Views(v,ready,start,count);
        }
        for(Views w:group) w.start();
        if(!ready.await(10,TimeUnit.SECONDS)) throw new AssertionError();
        start.countDown();
        long made=0,bytes=0;
        for(Views w:group) {
            w.join();
            if(w.error!=null) throw new AssertionError(w.error);
            made+=w.callbacks;
            bytes+=w.bytes;
        }
        for(Views w:group) w.view.release();
        if(!root.release() || root.refCnt()!=0) throw new AssertionError("lifetime");
        if(emit) System.out.printf("%s,%d,%d,%d,%d,%d%n",mode,ids.size(),4*count,made,bytes,bytes-736*made);
    }
    public static void main(String[] args) throws Exception {
        ResourceLeakDetector.setLevel(ResourceLeakDetector.Level.PARANOID);
        System.out.println("mode,tracker_count,touches,callbacks,bytes,residual");
        String[] modes={"retain","duplicate","retainedDuplicate"};
        for(String m:modes) trial(m,10000,false);
        for(int i=0;i<3;i++) trial(modes[(i+Integer.parseInt(args[0]))%3],80000,true);
    }
}
