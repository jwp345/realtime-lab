package lab;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.*;
import io.netty.channel.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import java.net.*;
import java.io.*;
import java.util.*;
import java.util.concurrent.*;
import java.lang.management.*;
import java.util.concurrent.atomic.AtomicReference;

public final class Audit {
    static final int SIZE=256, CLIENTS=4;
    static final byte[] DATA=new byte[SIZE];
    static final com.sun.management.ThreadMXBean MX=(com.sun.management.ThreadMXBean)ManagementFactory.getThreadMXBean();
    static final Queue<long[]> STATS=new ConcurrentLinkedQueue<>();
    static final ThreadLocal<long[]> LOCAL=ThreadLocal.withInitial(()->{
        long[] s=new long[4]; STATS.add(s); return s;
    });
    static volatile boolean measuring;
    public static boolean cas(boolean result,Object hint) {
        if(measuring) LOCAL.get()[(hint==null?0:2)+(result?0:1)]++;
        return result;
    }

    // Condition on the sampling outcome, without changing the sampling interval.
    static ByteBuf choose(ByteBufAllocator allocator,boolean tracked) {
        for(int i=0;i<10000;i++) {
            ByteBuf b=allocator.directBuffer(SIZE,SIZE);
            if(b.getClass().getSimpleName().equals("AdvancedLeakAwareByteBuf")==tracked)
                return b.writeBytes(DATA);
            b.release();
        }
        throw new AssertionError("sample");
    }

    static long[] counters(EventLoopGroup workers) throws Exception {
        long bytes=0,cpu=0;
        for(var loop:workers) {
            long id=loop.submit(()->Thread.currentThread().threadId()).get();
            bytes+=MX.getThreadAllocatedBytes(id);
            cpu+=MX.getThreadCpuTime(id);
        }
        return new long[]{bytes,cpu};
    }

    static final List<GarbageCollectorMXBean> GC=ManagementFactory.getGarbageCollectorMXBeans();
    static final CompilationMXBean JIT=ManagementFactory.getCompilationMXBean();
    static long[] snapshot() {
        long count=0,ms=0;
        for(var bean:GC) {count+=bean.getCollectionCount();ms+=bean.getCollectionTime();}
        return new long[]{count,ms,JIT.getTotalCompilationTime()};
    }

    public static void main(String[] args) throws Exception {
        int loops=4, batch=32;
        String kind=args[0];
        boolean natural=kind.equals("natural");
        int windows=Integer.parseInt(args[3]);
        if(Runtime.getRuntime().availableProcessors()!=12) throw new AssertionError("cpu");
        Arrays.fill(DATA,(byte)93);
        var alloc=(kind.equals("pooled") || kind.equals("local"))?(ByteBufAllocator)PooledByteBufAllocator.DEFAULT:UnpooledByteBufAllocator.DEFAULT;
        var boss=new NioEventLoopGroup(1);
        var workers=new NioEventLoopGroup(loops);
        var pool=Executors.newFixedThreadPool(CLIENTS);
        var failure=new AtomicReference<Throwable>();
        List<Socket> sockets=new ArrayList<>();
        Channel server=null;
        ByteBuf[] roots=new ByteBuf[natural?1024:kind.equals("local")?CLIENTS:1];
        int sampled=0;
        for(int i=0;i<roots.length;i++) {
            roots[i]=natural?alloc.directBuffer(SIZE,SIZE).writeBytes(DATA):choose(alloc,!kind.equals("miss"));
            if(roots[i].getClass().getSimpleName().equals("AdvancedLeakAwareByteBuf")) sampled++;
        }
        var ids=new java.util.concurrent.atomic.AtomicInteger();
        try {
            server=new ServerBootstrap().group(boss,workers).channel(NioServerSocketChannel.class)
              .childOption(ChannelOption.TCP_NODELAY,true)
              .childHandler(new ChannelInitializer<Channel>() {
                protected void initChannel(Channel c) {
                    ByteBuf root=roots[ids.getAndIncrement()%roots.length];
                    c.pipeline().addLast(new SimpleChannelInboundHandler<ByteBuf>() {
                        int ordinal=-2048;
                        protected void channelRead0(ChannelHandlerContext ctx,ByteBuf in) {
                            // One request is one byte. Each response owns an independent index and reference.
                            for(int j=0;j<in.readableBytes();j++)
                                ctx.write((natural?roots[(ordinal++ >>> 7)&1023]:root).retainedDuplicate());
                            ctx.flush();
                        }
                        public void exceptionCaught(ChannelHandlerContext ctx,Throwable cause) {
                            failure.compareAndSet(null,cause); ctx.close();
                        }
                    });
                }
              }).bind("127.0.0.1",0).sync().channel();
            for(int i=0;i<CLIENTS;i++) {
                var s=new Socket(); s.setTcpNoDelay(true); s.setSoTimeout(20000);
                s.connect(server.localAddress(),3000); sockets.add(s);
            }
            for(int phase=0;phase<=windows;phase++) {
                int n=phase==0?2048:natural?131072:16384;
                var start=new CountDownLatch(1);
                var ready=new CountDownLatch(CLIENTS);
                var tasks=new ArrayList<Future<long[]>>();
                for(var s:sockets) tasks.add(pool.submit(()->{
                    byte[] req=new byte[batch],reply=new byte[SIZE*batch];
                    long[] times=new long[n/batch];
                    var in=new DataInputStream(s.getInputStream());
                    var out=s.getOutputStream();
                    ready.countDown(); start.await();
                    for(int i=0;i<times.length;i++) {
                        long t=System.nanoTime();
                        out.write(req); in.readFully(reply);
                        times[i]=System.nanoTime()-t;
                        for(byte x:reply) if(x!=93) throw new AssertionError("payload");
                    }
                    return times;
                }));
                if(!ready.await(10,TimeUnit.SECONDS)) throw new AssertionError();
                long[] from=counters(workers);
                long[] gc=snapshot();
                measuring=phase>0;
                long begin=System.nanoTime(); start.countDown();
                long[] latency=new long[CLIENTS*n/batch];
                int i=0;
                for(var task:tasks) {
                    var times=task.get(60,TimeUnit.SECONDS);
                    System.arraycopy(times,0,latency,i,times.length); i+=times.length;
                }
                long elapsed=System.nanoTime()-begin;
                long[] to=counters(workers);
                long[] end=snapshot();
                measuring=false;
                if(failure.get()!=null) throw new AssertionError(failure.get());
                for(var b:roots) if(b.refCnt()!=1) throw new AssertionError("refCnt "+b.refCnt());
                if(phase==0) continue;
                Arrays.sort(latency);
                long[] sum=new long[4];
                for(long[] s:STATS) for(int j=0;j<4;j++) { sum[j]+=s[j]; s[j]=0; }
                System.out.printf(Locale.ROOT,"%s,%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d%n",
                    args[1],args[2],kind,phase,sampled,n*CLIENTS,elapsed,to[0]-from[0],to[1]-from[1],
                    latency[(int)Math.ceil(latency.length*.99)-1],end[0]-gc[0],end[1]-gc[1],end[2]-gc[2],
                    sum[0],sum[1],sum[2],sum[3],latency[latency.length-1]);
            }
        } finally {
            for(var s:sockets) s.close();
            if(server!=null) server.close().sync();
            pool.shutdownNow();
            workers.shutdownGracefully(0,3,TimeUnit.SECONDS).sync();
            boss.shutdownGracefully(0,3,TimeUnit.SECONDS).sync();
            for(var b:roots) if(!b.release()) throw new AssertionError();
        }
    }
}
