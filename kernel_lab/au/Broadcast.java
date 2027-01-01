package lab;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.*;
import io.netty.channel.*;
import io.netty.channel.group.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import io.netty.util.concurrent.GlobalEventExecutor;
import java.io.*;
import java.net.*;
import java.util.*;
import java.util.concurrent.*;

public final class Broadcast {
    static final int CLIENTS=8, SIZE=256;
    static final Queue<long[]> ALL=new ConcurrentLinkedQueue<>();
    static final ThreadLocal<long[]> LOCAL=ThreadLocal.withInitial(()->{
        long[] a=new long[6]; ALL.add(a); return a;
    });
    static volatile boolean enabled;
    static final boolean DIAG=Boolean.getBoolean("diag");
    static final Set<Object> roots=Collections.newSetFromMap(new IdentityHashMap<>());
    static final Queue<Map<Object,Integer>> failed=new ConcurrentLinkedQueue<>();
    static final ThreadLocal<Map<Object,Integer>> failures=ThreadLocal.withInitial(()->{
        Map<Object,Integer> map=new IdentityHashMap<>(); failed.add(map); return map;
    });
    static final Queue<String> examples=new ConcurrentLinkedQueue<>();
    public static void identify(boolean success,int n,Object tracker) {
        count(success,n);
        if(!enabled || success) return;
        Map<Object,Integer> map=failures.get();
        if(map.isEmpty()) {
            var names=new ArrayList<String>();
            for(var f:Thread.currentThread().getStackTrace()) {
                if(f.getClassName().startsWith("io.netty.")) names.add(f.getClassName().substring(9)+"."+f.getMethodName());
                if(names.size()==9) break;
            }
            examples.add(String.join(" > ",names));
        }
        map.merge(tracker,1,Integer::sum);
    }
    static void register(ByteBuf msg) {
        for(Class<?> c=msg.getClass();c!=null;c=c.getSuperclass()) {
            try {
                var f=c.getDeclaredField("leak"); f.setAccessible(true);
                if(!roots.add(f.get(msg))) throw new AssertionError();
                return;
            } catch(NoSuchFieldException ignored) {
            } catch(IllegalAccessException e) { throw new AssertionError(e); }
        }
    }
    public static void count(boolean success,int n) {
        if (enabled) LOCAL.get()[(n<4?0:n<8?2:4)+(success?0:1)]++;
    }

    static void drain(EventLoopGroup workers) throws Exception {
        for (var loop:workers) loop.submit(()->{}).sync();
    }

    public static void main(String[] args) throws Exception {
        int loops=Integer.parseInt(args[0]), total=Integer.parseInt(args[3]);
        boolean inside=args[1].equals("inside");
        ByteBufAllocator alloc=args[2].equals("pooled")?PooledByteBufAllocator.DEFAULT:UnpooledByteBufAllocator.DEFAULT;
        EventLoopGroup boss=new NioEventLoopGroup(1), workers=new NioEventLoopGroup(loops);
        ChannelGroup group=new DefaultChannelGroup(GlobalEventExecutor.INSTANCE);
        CountDownLatch ready=new CountDownLatch(CLIENTS);
        var readers=Executors.newFixedThreadPool(CLIENTS);
        List<Future<?>> fs=new ArrayList<>();
        Channel server=null;
        try {
            server=new ServerBootstrap().group(boss,workers).channel(NioServerSocketChannel.class)
                .childOption(ChannelOption.TCP_NODELAY,true)
                .childHandler(new ChannelInitializer<Channel>() {
                    protected void initChannel(Channel c) {
                        c.pipeline().addLast(new ChannelInboundHandlerAdapter() {
                            public void channelActive(ChannelHandlerContext ctx) {
                                group.add(ctx.channel()); ready.countDown(); ctx.fireChannelActive();
                            }
                        });
                    }
                }).bind("127.0.0.1",0).sync().channel();
            for (int j=0;j<CLIENTS;j++) {
                Socket s=new Socket();
                s.connect(server.localAddress(),5000);
                s.setSoTimeout(30000);
                fs.add(readers.submit(()->{
                    try(s; var in=new DataInputStream(new BufferedInputStream(s.getInputStream()))) {
                        for(int i=-256;i<total;i++) {
                            if(in.readInt()!=i) throw new AssertionError("sequence");
                            in.skipNBytes(SIZE-4);
                        }
                        if(in.read()!=-1) throw new AssertionError("extra data");
                    }
                    return null;
                }));
            }
            if(!ready.await(10,TimeUnit.SECONDS)) throw new AssertionError();
            EventLoop producer=group.iterator().next().eventLoop();
            for(int round=0;round<2;round++) {
                int start=round==0?-256:0, end=round==0?0:total;
                enabled=round==1;
                for(int i=start;i<end;) {
                    int lo=i, hi=i=Math.min(i+32,end);
                    var pending=new ArrayList<ChannelGroupFuture>();
                    Runnable send=()->{
                        for(int k=lo;k<hi;k++) {
                            ByteBuf msg=alloc.directBuffer(SIZE,SIZE);
                            if(DIAG && enabled) register(msg);
                            msg.writeInt(k).writeZero(SIZE-4);
                            pending.add(group.writeAndFlush(msg));
                        }
                    };
                    if(inside) producer.submit(send).sync(); else send.run();
                    for(var f:pending) f.sync();
                }
                drain(workers);
            }
            enabled=false;
            group.close().sync();
            for(var f:fs) f.get(30,TimeUnit.SECONDS);
            long[] sum=new long[6];
            for(long[] a:ALL) for(int j=0;j<a.length;j++) sum[j]+=a[j];
            System.out.printf("%s,%s,%s,%s,%s,%d,%d",args[4],System.getProperty("io.netty.leakDetection.level"),
                loops,args[1],args[2],total,ALL.size());
            for(long n:sum) System.out.print(","+n);
            System.out.println();
            if(DIAG) {
                Map<Object,Integer> all=new IdentityHashMap<>();
                for(var map:failed) map.forEach((key,v)->all.merge(key,v,Integer::sum));
                int other=0,hits=0,rootFailures=0;
                for(var e:all.entrySet()) {
                    if(roots.contains(e.getKey())) { hits++; rootFailures+=e.getValue(); }
                    else other+=e.getValue();
                }
                if(rootFailures+other!=sum[1]+sum[3]+sum[5]) throw new AssertionError();
                System.out.printf("roots=%d affected=%d rootFailures=%d otherFailures=%d%n",roots.size(),hits,rootFailures,other);
                examples.stream().distinct().sorted().forEach(System.out::println);
            }
        } finally {
            if(server!=null) server.close().sync();
            group.close().sync();
            readers.shutdownNow();
            workers.shutdownGracefully(0,5,TimeUnit.SECONDS).sync();
            boss.shutdownGracefully(0,5,TimeUnit.SECONDS).sync();
        }
    }
}
