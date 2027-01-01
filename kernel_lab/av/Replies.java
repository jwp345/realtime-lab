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
import java.lang.management.ManagementFactory;
import java.util.concurrent.atomic.AtomicReference;

public final class Replies {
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

    public static void main(String[] args) throws Exception {
        int loops=Integer.parseInt(args[0]), batch=Integer.parseInt(args[3]), perClient=Integer.parseInt(args[4]);
        String kind=args[2];
        if(perClient%batch!=0 || 2048%batch!=0) throw new AssertionError();
        Arrays.fill(DATA,(byte)93);
        var alloc=args[1].equals("pooled")?(ByteBufAllocator)PooledByteBufAllocator.DEFAULT:UnpooledByteBufAllocator.DEFAULT;
        var boss=new NioEventLoopGroup(1);
        var workers=new NioEventLoopGroup(loops);
        var pool=Executors.newFixedThreadPool(CLIENTS);
        var failure=new AtomicReference<Throwable>();
        List<Socket> sockets=new ArrayList<>();
        Channel server=null;
        ByteBuf[] roots=new ByteBuf[kind.equals("local")?CLIENTS:1];
        for(int i=0;i<roots.length;i++) roots[i]=choose(alloc,!kind.equals("miss"));
        var ids=new java.util.concurrent.atomic.AtomicInteger();
        try {
            server=new ServerBootstrap().group(boss,workers).channel(NioServerSocketChannel.class)
              .childOption(ChannelOption.TCP_NODELAY,true)
              .childHandler(new ChannelInitializer<Channel>() {
                protected void initChannel(Channel c) {
                    ByteBuf root=roots[ids.getAndIncrement()%roots.length];
                    c.pipeline().addLast(new SimpleChannelInboundHandler<ByteBuf>() {
                        protected void channelRead0(ChannelHandlerContext ctx,ByteBuf in) {
                            // One request is one byte. Each response owns an independent index and reference.
                            for(int j=0;j<in.readableBytes();j++)
                                ctx.write(kind.equals("fresh")?alloc.directBuffer(SIZE,SIZE).writeBytes(DATA):root.retainedDuplicate());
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
            for(int phase=0;phase<2;phase++) {
                int n=phase==0?2048:perClient;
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
                measuring=phase==1;
                long begin=System.nanoTime(); start.countDown();
                long[] latency=new long[CLIENTS*n/batch];
                int i=0;
                for(var task:tasks) {
                    var times=task.get(60,TimeUnit.SECONDS);
                    System.arraycopy(times,0,latency,i,times.length); i+=times.length;
                }
                long elapsed=System.nanoTime()-begin;
                long[] to=counters(workers);
                measuring=false;
                if(failure.get()!=null) throw new AssertionError(failure.get());
                for(var b:roots) if(b.refCnt()!=1) throw new AssertionError("refCnt "+b.refCnt());
                if(phase==0) continue;
                Arrays.sort(latency);
                long[] sum=new long[4];
                for(long[] s:STATS) for(int j=0;j<4;j++) sum[j]+=s[j];
                System.out.printf(Locale.ROOT,"%s,%s,%s,%s,%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d%n",
                    args[5],args[6],loops,args[1],kind,batch,n*CLIENTS,elapsed,to[0]-from[0],to[1]-from[1],
                    latency[(int)Math.ceil(latency.length*.99)-1],sum[0],sum[1],sum[2],sum[3]);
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
