package aq;

import com.sun.management.ThreadMXBean;
import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.*;
import io.netty.channel.*;
import io.netty.channel.epoll.*;
import io.netty.util.ResourceLeakDetector;
import java.io.*;
import java.lang.management.*;
import java.util.*;
import java.util.concurrent.TimeUnit;

public class Server {
    static final ThreadMXBean mx=(ThreadMXBean)ManagementFactory.getThreadMXBean();
    static final long[] ids=new long[2];
    static long allocated() {
        return mx.getThreadAllocatedBytes(ids[0])+mx.getThreadAllocatedBytes(ids[1]);
    }
    static class Pass extends ChannelInboundHandlerAdapter {
        public void channelRead(ChannelHandlerContext c,Object m) { c.fireChannelRead(m); }
    }
    static class Echo extends ChannelInboundHandlerAdapter {
        public void channelRead(ChannelHandlerContext c,Object m) {
            ByteBuf b=(ByteBuf)m;
            int n=b.readableBytes();
            ByteBuf response=c.alloc().directBuffer(n,n);
            try { response.writeBytes(b); } finally { b.release(); }
            c.writeAndFlush(response);
        }
    }
    public static void main(String[] args) throws Exception {
        if (!ResourceLeakDetector.getLevel().name().equals(args[0])) throw new AssertionError();
        Epoll.ensureAvailability();
        EventLoopGroup boss=new EpollEventLoopGroup(1), group=new EpollEventLoopGroup(2);
        for(int i=0;i<2;i++) ids[i]=group.next().submit(()->Thread.currentThread().threadId()).get();
        if(ids[0]==ids[1] || allocated()<0) throw new AssertionError();
        try {
            Channel server=new ServerBootstrap().group(boss,group).channel(EpollServerSocketChannel.class)
                .childOption(ChannelOption.TCP_NODELAY,true)
                .childOption(ChannelOption.ALLOCATOR,PooledByteBufAllocator.DEFAULT)
                .childHandler(new ChannelInitializer<Channel>() {
                    protected void initChannel(Channel ch) {
                        for(int i=0;i<8;i++) ch.pipeline().addLast(new Pass());
                        ch.pipeline().addLast(new Echo());
                    }
                }).bind("127.0.0.1",0).sync().channel();
            int port=((java.net.InetSocketAddress)server.localAddress()).getPort();
            Process p=new ProcessBuilder(args[1],""+port,args[2]).redirectError(ProcessBuilder.Redirect.INHERIT).start();
            BufferedReader in=p.inputReader();
            PrintWriter out=new PrintWriter(p.getOutputStream(),true);
            var runtime=ManagementFactory.getRuntimeMXBean();
            var gc=ManagementFactory.getGarbageCollectorMXBeans();
            for(String phase:List.of("warm","settle","fixed","busy")) {
                if (!phase.equals(in.readLine())) throw new IOException("phase "+phase);
                long count=gc.stream().mapToLong(GarbageCollectorMXBean::getCollectionCount).sum();
                long ms=gc.stream().mapToLong(GarbageCollectorMXBean::getCollectionTime).sum();
                long before=allocated(), start=runtime.getUptime();
                out.println("go");
                String result=Objects.requireNonNull(in.readLine());
                long end=runtime.getUptime(), bytes=allocated()-before;
                count=gc.stream().mapToLong(GarbageCollectorMXBean::getCollectionCount).sum()-count;
                ms=gc.stream().mapToLong(GarbageCollectorMXBean::getCollectionTime).sum()-ms;
                System.out.printf("%s,%s,%s,%d,%d,%d,%d,%d%n",args[0],phase,result,start,end,bytes,count,ms);
            }
            if(p.waitFor()!=0) throw new IOException("client failed");
            server.close().sync();
        } finally {
            boss.shutdownGracefully(0,2,TimeUnit.SECONDS).sync();
            group.shutdownGracefully(0,2,TimeUnit.SECONDS).sync();
        }
    }
}
