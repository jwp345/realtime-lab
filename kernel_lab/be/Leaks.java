package lab;

import io.netty.buffer.ByteBuf;
import io.netty.buffer.UnpooledByteBufAllocator;
import io.netty.util.ResourceLeakHint;
import java.io.*;
import java.util.concurrent.*;
import java.util.logging.*;
import java.util.zip.GZIPOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;

public final class Leaks extends Handler {
    static final ExecutorService executor=Executors.newFixedThreadPool(2);
    static final ArrayList<String> reports=new ArrayList<>();

    @Override public void publish(LogRecord event) {
        String text=event.getMessage();
        if (text.contains("LEAK:")) reports.add(text);
    }
    @Override public void flush() {}
    @Override public void close() {}

    static ByteBuf allocatePacket() {
        ByteBuf b=UnpooledByteBufAllocator.DEFAULT.directBuffer(256,256);
        if(!b.getClass().getSimpleName().equals("AdvancedLeakAwareByteBuf")) throw new AssertionError();
        return b;
    }
    static void abandonDelivery(ByteBuf b, Object hint) {
        b.touch(hint); // this peer intentionally omits release()
    }
    static void finishDelivery(ByteBuf b) {
        if(b.release()) throw new AssertionError("must retain one reference");
    }
    static void await(CountDownLatch l) {
        try {
            if(!l.await(5,TimeUnit.SECONDS)) throw new AssertionError("latch");
        } catch(InterruptedException e) {throw new AssertionError(e);}
    }
    static void race(ByteBuf b,String name,boolean forced) throws Exception {
        CountDownLatch entered=new CountDownLatch(1), released=new CountDownLatch(1);
        CyclicBarrier start=new CyclicBarrier(2);
        ResourceLeakHint delayed=()->{
            entered.countDown(); // old head already read by record0
            await(released);
            return name;
        };
        var left=executor.submit(()->{
            start.await(5,TimeUnit.SECONDS);
            abandonDelivery(b,forced ? delayed : (Object)name);
            return true;
        });
        var right=executor.submit(()->{
            start.await(5,TimeUnit.SECONDS);
            if(forced) await(entered);
            finishDelivery(b);
            released.countDown();
            return true;
        });
        left.get(10,TimeUnit.SECONDS);
        right.get(10,TimeUnit.SECONDS);
    }
    static void produce(String scenario,int i) throws Exception {
        ByteBuf b=allocatePacket();
        String id=scenario+"-"+i;
        b.touch("CASE-"+(scenario.equals("dedup")?"same":id));
        b.retain();
        String owner="OWNER-"+id;
        if(scenario.equals("serial")) {
            finishDelivery(b);
            abandonDelivery(b,owner);
        } else {
            race(b,owner,scenario.equals("forced") || scenario.equals("dedup"));
        }
        if(scenario.equals("churn")) {
            for(int k=0;k<32;k++) b.touch("LATER-"+k);
        }
        if(b.refCnt()!=1) throw new AssertionError("leak setup");
        // Drop the final Java reference without release. Only run in an isolated test JVM.
    }
    static void collect() throws Exception {
        System.gc();
        Thread.sleep(60);
        for(int i=0;i<8;i++) allocatePacket().release(); // drain reference queue
    }
    public static void main(String[] args) throws Exception {
        Logger root=Logger.getLogger("");
        for(Handler h:root.getHandlers()) root.removeHandler(h);
        root.addHandler(new Leaks());
        boolean dedup=args[1].equals("dedup");
        int total=0;
        try {
            for(String s:dedup?new String[]{"dedup"}:new String[]{"serial","forced","race","churn"}) {
                int n=s.equals("race")||s.equals("churn")?512:64;
                for(int i=0;i<n;i++) produce(s,i);
                total+=n;
            }
        } finally {
            executor.shutdownNow();
            if(!executor.awaitTermination(10,TimeUnit.SECONDS)) throw new AssertionError("workers");
        }
        for(int i=0;i<20 && (i<5 || (!dedup && reports.size()!=total));i++) collect();
        try(var f=new PrintWriter(new OutputStreamWriter(new GZIPOutputStream(
                new FileOutputStream(args[0]+".log.gz")),StandardCharsets.UTF_8))) {
            for(String text:reports) f.println(text);
            if(f.checkError()) throw new IOException();
        }
        System.out.println(args[0]+" "+reports.size()+"/"+total);
        if(reports.isEmpty() || (!dedup && reports.size()!=total)) throw new AssertionError("report count");
    }
}
