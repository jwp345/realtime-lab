package lab;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.*;
import io.netty.channel.Channel;
import io.netty.channel.ChannelInitializer;
import io.netty.channel.ChannelOption;
import io.netty.channel.group.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import io.netty.util.concurrent.ImmediateEventExecutor;
import java.lang.management.*;
import java.net.*;
import java.nio.ByteBuffer;
import java.nio.channels.*;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.TimeUnit;

public final class Arena {
    static final int SIZE=256;
    static final byte[] payload=new byte[SIZE];
    static final com.sun.management.OperatingSystemMXBean os=
        (com.sun.management.OperatingSystemMXBean)ManagementFactory.getOperatingSystemMXBean();
    static final com.sun.management.ThreadMXBean mx=
        (com.sun.management.ThreadMXBean)ManagementFactory.getThreadMXBean();
    static long gc(boolean time) {
        long sum=0;
        for(var bean: ManagementFactory.getGarbageCollectorMXBeans())
            sum+=time?bean.getCollectionTime():bean.getCollectionCount();
        return sum;
    }
    static ByteBuf packet(ByteBufAllocator alloc, String policy) {
        for(int i=0;i<100000;i++) {
            ByteBuf b=alloc.directBuffer(SIZE,SIZE);
            if(policy.equals("natural") || tracked(b)==policy.equals("hit"))
                return b.writeBytes(payload);
            b.release();
        }
        throw new AssertionError("sampling");
    }
    static boolean tracked(ByteBuf b) {
        return b.getClass().getSimpleName().equals("AdvancedLeakAwareByteBuf");
    }
    static long q(long[] a,int k) {return a[(int)((a.length*(long)k+999)/1000)-1];}
    static long allocated(long[] ids) {
        long sum=0;
        for(long id:ids) sum+=mx.getThreadAllocatedBytes(id);
        return sum;
    }
    public static void main(String[] a) throws Exception {
        int clients=Integer.parseInt(a[0]), rounds=Integer.parseInt(a[1]), keys=Integer.parseInt(a[2]);
        String policy=a[3];
        boolean fresh=policy.equals("fresh");
        ByteBufAllocator alloc=a[4].equals("pooled")?PooledByteBufAllocator.DEFAULT:UnpooledByteBufAllocator.DEFAULT;
        var boss=new NioEventLoopGroup(1);
        var workers=new NioEventLoopGroup(4);
        var group=new DefaultChannelGroup(ImmediateEventExecutor.INSTANCE);
        var sockets=new ArrayList<SocketChannel>();
        Channel server=null;
        ByteBuf[] cache=new ByteBuf[keys];
        Arrays.fill(payload,(byte)93);
        try(Selector selector=Selector.open()) {
            if(!fresh) for(int i=0;i<keys;i++) cache[i]=packet(alloc,policy);
            server=new ServerBootstrap().group(boss,workers).channel(NioServerSocketChannel.class)
                .childOption(ChannelOption.TCP_NODELAY,true)
                .childHandler(new ChannelInitializer<Channel>() {
                    protected void initChannel(Channel c) { group.add(c); }
                }).bind("127.0.0.1",0).sync().channel();
            for(int i=0;i<clients;i++) {
                var s=SocketChannel.open(server.localAddress());
                sockets.add(s);
                s.configureBlocking(false);
                s.register(selector,SelectionKey.OP_READ,ByteBuffer.allocate(SIZE));
            }
            for(int i=0;i<10000 && group.size()!=clients;i++) Thread.sleep(1);
            if(group.size()!=clients) throw new AssertionError("clients");
            long[] ids=new long[5];
            ids[0]=Thread.currentThread().threadId();
            int k=1;
            for(var w:workers) ids[k++]=w.submit(()->Thread.currentThread().threadId()).get();
            for(int phase=0;phase<2;phase++) {
                int n=phase==0?Integer.getInteger("warm",128):rounds;
                long[] times=new long[n*clients], ticks=new long[n];
                long[] keyTime=new long[keys];
                int[] hits=new int[keys], uses=new int[keys];
                if(phase==1 && Boolean.getBoolean("gate")) {
                    Files.createFile(Path.of("ready"));
                    for(int i=0;i<3000 && !Files.exists(Path.of("go"));i++) Thread.sleep(10);
                    if(!Files.exists(Path.of("go"))) throw new AssertionError("gate");
                }
                // measurement start
                long g=gc(false), ms=gc(true), bytes=allocated(ids), cpu=os.getProcessCpuTime();
                long begin=System.nanoTime();
                for(int i=0;i<n;i++) {
                    int idx=i%keys;
                    long start=System.nanoTime();
                    ByteBuf b=fresh?packet(alloc,"natural"):cache[idx].retain();
                    uses[idx]++;
                    if(tracked(b)) hits[idx]++;
                    var writes=group.writeAndFlush(b);
                    int left=clients;
                    while(left>0) {
                        if(selector.select(5000)==0) {
                            if(System.nanoTime()-start>10000000000L) throw new AssertionError("timeout");
                            continue;
                        }
                        var it=selector.selectedKeys().iterator();
                        while(it.hasNext()) {
                            var key=it.next();
                            it.remove();
                            var buf=(ByteBuffer)key.attachment();
                            if(((SocketChannel)key.channel()).read(buf)<0) throw new AssertionError("EOF");
                            if(!buf.hasRemaining()) {
                                times[i*clients+clients-left--]=System.nanoTime()-start;
                                if(!Arrays.equals(buf.array(),payload)) throw new AssertionError("payload");
                                buf.clear();
                            }
                        }
                    }
                    writes.sync();
                    if(writes.isPartialFailure() || group.size()!=clients) throw new AssertionError("write");
                    ticks[i]=System.nanoTime()-start;
                    keyTime[idx]+=ticks[i];
                }
                long elapsed=System.nanoTime()-begin;
                cpu=os.getProcessCpuTime()-cpu;
                bytes=allocated(ids)-bytes;
                g=gc(false)-g;
                ms=gc(true)-ms;
                // measurement end
                for(var w:workers) w.submit(()->{}).get();
                for(var b:cache) if(b!=null && b.refCnt()!=1) throw new AssertionError("refCnt");
                if(phase==0) continue;
                Arrays.sort(times);
                Arrays.sort(ticks);
                int count=Arrays.stream(hits).sum();
                System.out.printf("%s,%s,%s,%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d",
                    a[5],a[6],System.getProperty("io.netty.leakDetection.level"),a[4],policy,
                    clients,n,keys,count,elapsed,cpu,bytes,g,ms,q(times,500),q(times,990),q(times,999),
                    q(ticks,990),ticks[n-1]);
                // measurement counters
                System.out.println();
                if(keys>1) for(int j=0;j<keys;j++)
                    System.err.printf("KEY,%s,%d,%d,%d,%d%n",a[5],j,uses[j],hits[j],keyTime[j]);
            }
        } finally {
            for(var s:sockets) s.close();
            group.close().awaitUninterruptibly();
            if(server!=null) server.close().sync();
            workers.shutdownGracefully(0,3,TimeUnit.SECONDS).sync();
            boss.shutdownGracefully(0,3,TimeUnit.SECONDS).sync();
            for(var b:cache) if(b!=null && !b.release()) throw new AssertionError("release");
        }
    }
}
