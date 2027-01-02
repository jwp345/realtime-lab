package lab;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.UnpooledByteBufAllocator;
import io.netty.channel.*;
import io.netty.channel.group.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import io.netty.util.concurrent.ImmediateEventExecutor;
import java.io.*;
import java.net.*;
import java.nio.ByteBuffer;
import java.nio.channels.Selector;
import java.nio.channels.SelectionKey;
import java.nio.channels.SocketChannel;
import java.util.*;
import java.util.concurrent.*;
import java.util.zip.GZIPOutputStream;

public class Open {
    static final int N=100, K=2500;
    static final long STEP=4_000_000L;
    static final String HOST="127.0.0.1";
    public static void main(String[] args) throws Exception {
        if(args.length==3) {
            client(Integer.parseInt(args[0]),Integer.parseInt(args[1]),args[2]);
            return;
        }
        var boss=new NioEventLoopGroup(1);
        var workers=new NioEventLoopGroup(4);
        var group=new DefaultChannelGroup(ImmediateEventExecutor.INSTANCE);
        Arrays.fill(Arena.payload,(byte)93);
        var cache=Arena.packet(UnpooledByteBufAllocator.DEFAULT,"hit");
        var server=new ServerBootstrap().group(boss,workers).channel(NioServerSocketChannel.class)
            .childOption(ChannelOption.TCP_NODELAY,true)
            .childHandler(new ChannelInitializer<Channel>() {
                protected void initChannel(Channel c) { group.add(c); }
            }).bind(HOST,0).sync().channel();
        try(var listener=new ServerSocket(0,1,InetAddress.getByName(HOST))) {
            int port=((InetSocketAddress)server.localAddress()).getPort();
            Process p=new ProcessBuilder("java","-Xms128m","-Xmx128m","-cp",System.getProperty("java.class.path"),
                "lab.Open",""+port,""+listener.getLocalPort(),args[0]).inheritIO().start();
            listener.setSoTimeout(15000);
            try(var control=listener.accept()) {
                var in=new DataInputStream(control.getInputStream());
                var out=control.getOutputStream();
                for(int i=0;i<5000 && group.size()!=N;i++) Thread.sleep(1);
                if(group.size()!=N) throw new AssertionError();
                var all=new ChannelGroupFuture[K];
                out.write(1);
                for(int i=0;i<K;i++) {
                    if(in.readInt()!=i || group.size()!=N) throw new AssertionError();
                    all[i]=group.writeAndFlush(cache.retain());
                }
                for(var f:all) if(!f.sync().isSuccess() || java.util.stream.StreamSupport.stream(f.spliterator(),false).count()!=N) throw new AssertionError();
                for(var w:workers) w.submit(()->{}).get();
                if(cache.refCnt()!=1) throw new AssertionError();
                out.write(2);
                if(p.waitFor()!=0) throw new AssertionError();
                System.out.println(args[0]+" verified "+N*K+" writes");
            } finally { if(p.isAlive()) p.destroyForcibly(); }
        } finally {
            server.close().sync();
            group.close().sync();
            workers.shutdownGracefully(0,3,TimeUnit.SECONDS).sync();
            boss.shutdownGracefully(0,3,TimeUnit.SECONDS).sync();
            if(!cache.release()) throw new AssertionError();
        }
    }

    static void client(int port,int ctrl,String file) throws Exception {
        long[][] times=new long[N][K];
        long[] lag=new long[K];
        int[] count=new int[N];
        var buf=new ByteBuffer[N];
        byte[] payload=new byte[256];
        Arrays.fill(payload,(byte)93);
        try(var sel=Selector.open()) {
            for(int i=0;i<N;i++) {
                buf[i]=ByteBuffer.allocate(256);
                var s=SocketChannel.open(new InetSocketAddress(HOST,port));
                s.configureBlocking(false);
                s.register(sel,SelectionKey.OP_READ,i);
            }
            try(var c=new Socket(HOST,ctrl)) {
                c.setTcpNoDelay(true);
                var out=new DataOutputStream(c.getOutputStream());
                if(c.getInputStream().read()!=1) throw new AssertionError();
                long base=System.nanoTime()+100_000_000;
                var sender=new FutureTask<Void>(()->{
                    for(int i=0;i<K;i++) {
                        long due=base+STEP*i, remaining;
                        while((remaining=due-System.nanoTime())>0)
                            java.util.concurrent.locks.LockSupport.parkNanos(remaining);
                        lag[i]=System.nanoTime()-due;
                        out.writeInt(i);
                    }
                    return null;
                });
                new Thread(sender).start();
                int left=N*K;
                while(left>0) {
                    if(sel.select(15000)==0 && System.nanoTime()>base+K*STEP+15000000000L)
                        throw new AssertionError("deadline");
                    var it=sel.selectedKeys().iterator();
                    while(it.hasNext()) {
                        var key=it.next();
                        it.remove();
                        int j=(int)key.attachment();
                        if(((SocketChannel)key.channel()).read(buf[j])<0) throw new EOFException();
                        if(!buf[j].hasRemaining()) {
                            int i=count[j]++;
                            times[j][i]=System.nanoTime()-base-STEP*i;
                            if(!Arrays.equals(buf[j].array(),payload)) throw new AssertionError();
                            buf[j].clear();
                            left--;
                        }
                    }
                }
                sender.get();
                if(c.getInputStream().read()!=2) throw new AssertionError();
                for(var key:sel.keys()) key.channel().close();
            }
        }
        try(var out=new DataOutputStream(new GZIPOutputStream(new FileOutputStream(file)))) {
            for(int i=0;i<K;i++) {
                out.writeLong(lag[i]);
                for(int j=0;j<N;j++) {
                    if(count[j]!=K || times[j][i]<lag[i]) throw new AssertionError();
                    out.writeLong(times[j][i]);
                }
            }
        }
    }
}
