package an;

import com.sun.management.ThreadMXBean;
import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.*;
import io.netty.channel.*;
import io.netty.channel.epoll.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import io.netty.util.ResourceLeakDetector;
import java.io.*;
import java.lang.management.ManagementFactory;
import java.lang.reflect.Field;
import java.net.*;
import java.util.concurrent.*;

public class Echo extends ChannelInboundHandlerAdapter {
    static final ThreadMXBean mx = (ThreadMXBean) ManagementFactory.getThreadMXBean();
    static final int N = 2000;
    static volatile Thread worker;
    static boolean sending, allocating, delivered, sample;
    static String label, mode;
    static long allocAt, trackAt, closeAt, base, ordinal, anomalies;
    static final long[] events = new long[300];
    static long recordAt, recordBytes, recordModel, records, hints;
    static Field hint;
    public static void recordBegin() {
        if (Thread.currentThread()==worker) recordAt=bytes();
    }
    public static void recordEnd(Object t) throws Exception {
        if (Thread.currentThread()!=worker) return;
        long cost=bytes()-recordAt;
        if(t!=slots[0].tracker && t!=slots[1].tracker) return;
        Object r=head.get(t);
        int d=depth.getInt(r);
        records++;
        recordBytes+=cost;
        recordModel+=48+688*((d+31)/32);
        if (hint.get(r)!=null) hints++;
        if (sample) {
            System.err.println("access "+d+" "+cost+" "+hint.get(r));
            StackTraceElement[] frames=((Throwable)r).getStackTrace();
            for(int i=0;i<Math.min(frames.length,7);i++) System.err.println("  "+frames[i]);
        }
    }
    static Field head, depth;
    static Stats[] stats;
    static final Slot[] slots = {new Slot(),new Slot()};
    final CountDownLatch ready = new CountDownLatch(1);

    static class Slot {
        Object tracker;
        long track, alloc;
        int d, capacity;
    }
    static class Stats {
        long alloc, track, close, capacity;
        int n, start, end, mixed, wrong;
        void add(Slot s, int e, long c) {
            if (n>0 && (s.d!=start || e!=end)) mixed++;
            n++;
            start=s.d; end=e;
            alloc+=s.alloc; track+=s.track; close+=c; capacity+=s.capacity;
            if (s.tracker!=null && (s.track!=128+688*((start+31)/32) || c!=48+688*((e+31)/32))) wrong++;
        }
    }
    static long bytes() { return mx.getCurrentThreadAllocatedBytes(); }
    static Slot slot() { return slots[sending?1:0]; }
    static int read(Object t, String phase) {
        try {
            Throwable r = (Throwable)head.get(t);
            int n = depth.getInt(r);
            if (sample) {
                System.err.println(label+" "+phase+" depth="+n);
                for (StackTraceElement f:r.getStackTrace()) System.err.println("  "+f);
            }
            return n;
        } catch (Exception ex) { throw new AssertionError(ex); }
    }
    public static void allocBegin() {
        if (Thread.currentThread()!=worker) return;
        allocating=true;
        allocAt=bytes();
    }
    public static void allocEnd(Object o) {
        if (Thread.currentThread()!=worker) return;
        long cost=bytes()-allocAt;
        allocating=false;
        Slot s=slot();
        s.alloc=cost;
        s.capacity=((ByteBuf)o).capacity();
        if (s.tracker==null) stats[sending?1:0].add(s,0,0);
    }
    public static void trackBegin() {
        if (Thread.currentThread()==worker && allocating) trackAt=bytes();
    }
    public static void trackEnd(Object t) {
        if (Thread.currentThread()!=worker || !allocating || t==null) return;
        long cost=bytes()-trackAt;
        Slot s=slot();
        if (s.tracker!=null) throw new AssertionError("overlapping trackers");
        s.tracker=t; s.track=cost;
        s.d=read(t,sending?"out-track":"in-track");
    }
    public static void closeBegin() {
        if (Thread.currentThread()==worker) closeAt=bytes();
    }
    public static void closeEnd(Object t) {
        if (Thread.currentThread()!=worker) return;
        long cost=bytes()-closeAt;
        int i=t==slots[0].tracker?0:t==slots[1].tracker?1:-1;
        if (i<0) return;
        Slot s=slots[i];
        ordinal++;
        if (mode.startsWith("order") && anomalies<100) {
            int actualDepth=read(t,"end");
            long predicted=48+688*((actualDepth+31)/32);
            if(cost!=predicted) {
                int p=(int)anomalies++*3;
                events[p]=ordinal; events[p+1]=i; events[p+2]=cost-predicted;
            }
        }
        int k=i==0 && !delivered?2:i;
        int d=read(t,k==0?"in-close":k==1?"out-close":"unused-close");
        stats[k].add(s,d,cost);
        s.tracker=null;
        if (i==0) delivered=false;
    }

    public void channelActive(ChannelHandlerContext ctx) {
        worker=Thread.currentThread();
        ready.countDown();
        ctx.fireChannelActive();
    }
    public void channelRead(ChannelHandlerContext ctx,Object msg) {
        ByteBuf in=(ByteBuf)msg;
        if (in.readableBytes()!=1) throw new AssertionError();
        delivered=true;
        sending=true;
        ByteBuf out=ctx.alloc().directBuffer(1,1);
        sending=false;
        out.writeByte(in.readByte());
        in.release();
        ctx.writeAndFlush(out);
    }
    static class Pass extends ChannelInboundHandlerAdapter {
        public void channelRead(ChannelHandlerContext ctx,Object msg) { ctx.fireChannelRead(msg); }
    }
    static void exchange(Socket client, int count) throws Exception {
        InputStream in=client.getInputStream();
        OutputStream out=client.getOutputStream();
        for(int i=0;i<count;i++) {
            out.write(i&255);
            if(in.read()!=(i&255)) throw new AssertionError("echo mismatch");
        }
    }
    static Stats[] fresh() { return new Stats[]{new Stats(),new Stats(),new Stats()}; }
    static void run(boolean ep, int count) throws Exception {
        label=(ep?"epoll":"nio")+","+count;
        stats=fresh(); delivered=false;
        sample=(mode.equals("record") || mode.equals("sites")) && (count==0 || count==8);
        EventLoopGroup boss=ep?new EpollEventLoopGroup(1):new NioEventLoopGroup(1);
        EventLoopGroup group=ep?new EpollEventLoopGroup(1):new NioEventLoopGroup(1);
        Echo echo=new Echo();
        try {
            Channel server=new ServerBootstrap().group(boss,group)
                .channel(ep?EpollServerSocketChannel.class:NioServerSocketChannel.class)
                .childOption(ChannelOption.ALLOCATOR,PooledByteBufAllocator.DEFAULT)
                .childOption(ChannelOption.RCVBUF_ALLOCATOR,new FixedRecvByteBufAllocator(256))
                .childOption(ChannelOption.TCP_NODELAY,true)
                .childHandler(new ChannelInitializer<Channel>() {
                    protected void initChannel(Channel ch) {
                        for(int i=0;i<count;i++) ch.pipeline().addLast(new Pass());
                        ch.pipeline().addLast(echo);
                    }
                }).bind("127.0.0.1",0).sync().channel();
            try(Socket client=new Socket()) {
                client.setSoTimeout(5000);
                client.setTcpNoDelay(true);
                client.connect(server.localAddress());
                if(!echo.ready.await(5,TimeUnit.SECONDS)) throw new AssertionError("accept");
                exchange(client,1);
                group.next().submit(()->{sample=false;}).sync();
                exchange(client,mode.equals("order-warm")?12000:1000);
                group.next().submit(()->{
                    stats=fresh();
                    records=recordBytes=recordModel=hints=0;
                    base=bytes();
                }).sync();
                exchange(client,N);
                long total=group.next().submit(()->bytes()-base).get();
                for(int k=0;k<3;k++) {
                    Stats a=stats[k];
                    if(k>0 && a.n==0) continue;
                    System.out.printf("%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d%n",
                        mode,label,k,N,total,a.n,a.capacity,a.alloc,a.start,a.end,a.track,a.close,a.mixed,a.wrong,
                        records,recordBytes,recordModel,hints);
                }
                worker=null;
            }
            server.close().sync();
        } finally {
            boss.shutdownGracefully(0,2,TimeUnit.SECONDS).sync();
            group.shutdownGracefully(0,2,TimeUnit.SECONDS).sync();
        }
    }
    public static void main(String[] args) throws Exception {
        mode=args[0];
        Epoll.ensureAvailability();
        if (!mx.isThreadAllocatedMemoryEnabled()) throw new AssertionError();
        head=Class.forName("io.netty.util.ResourceLeakDetector$DefaultResourceLeak").getDeclaredField("head");
        head.setAccessible(true);
        depth=Throwable.class.getDeclaredField("depth");
        depth.setAccessible(true);
        hint=Class.forName("io.netty.util.ResourceLeakDetector$TraceRecord").getDeclaredField("hintString");
        hint.setAccessible(true);
        ResourceLeakDetector.setLevel(mode.endsWith("off")?ResourceLeakDetector.Level.DISABLED:ResourceLeakDetector.Level.PARANOID);
        if(mode.startsWith("order")) {
            for(int n:mode.equals("order-swap")?new int[]{1,0,2}:new int[]{0,1,2}) run(false,n);
            for(int i=0;i<anomalies*3;i+=3)
                System.err.println("close_number="+events[i]+" kind="+events[i+1]+" extra="+events[i+2]);
            return;
        }
        if(mode.equals("sites")) {
            run(false,0);
            run(true,0);
            return;
        }
        for(boolean ep:new boolean[]{false,true})
            for(int n:new int[]{0,1,2,3,4,5,6,7,8,12,16,24,32}) run(ep,n);
    }
}
