import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.ByteBuf;
import io.netty.buffer.ByteBufAllocator;
import io.netty.buffer.PooledByteBufAllocator;
import io.netty.channel.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import io.netty.util.ResourceLeakDetector;
import io.netty.util.ResourceLeakDetectorFactory;
import java.net.InetSocketAddress;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

public final class FirstSample extends DefaultMaxMessagesRecvByteBufAllocator {
    static final int N = 1100;
    static final ResourceLeakDetector.Level SIMPLE = ResourceLeakDetector.Level.SIMPLE;
    static final ResourceLeakDetector.Level OFF = ResourceLeakDetector.Level.DISABLED;
    final long[] durations = new long[N];
    final Class<?>[] types = new Class<?>[N];
    final CountDownLatch done = new CountDownLatch(1);
    final String mode;
    int received;

    FirstSample(String mode) {
        super(1);
        this.mode = mode;
    }

    @Override public Handle newHandle() {
        return new MaxMessageHandle() {
            @Override public int guess() { return 2048; }
            @Override public ByteBuf allocate(ByteBufAllocator allocator) {
                int i = received;
                if (i >= N) return super.allocate(allocator);
                // One channel, one worker, no other traffic in this JVM. Never toggle in a shared server.
                boolean sample = !mode.equals("off") && (i == 522 || i == 922 ||
                        (mode.equals("early") && i == 99));
                if (!mode.equals("random")) ResourceLeakDetector.setLevel(sample ? SIMPLE : OFF);
                long t = System.nanoTime();
                ByteBuf b = super.allocate(allocator);
                durations[i] = System.nanoTime() - t;
                types[i] = b.getClass();
                return b;
            }
        };
    }

    public static void main(String[] args) throws Exception {
        String mode = args[0];
        if (ResourceLeakDetector.getLevel() != SIMPLE) throw new AssertionError();
        if (!mode.equals("random")) ResourceLeakDetector.setLevel(OFF);
        FirstSample recv = new FirstSample(mode);
        NioEventLoopGroup boss = new NioEventLoopGroup(1), worker = new NioEventLoopGroup(1);
        try {
            Channel listener = new ServerBootstrap().group(boss, worker)
                .channel(NioServerSocketChannel.class)
                .childOption(ChannelOption.ALLOCATOR, PooledByteBufAllocator.DEFAULT)
                .childOption(ChannelOption.RCVBUF_ALLOCATOR, recv)
                .childOption(ChannelOption.TCP_NODELAY, true)
                .childHandler(new ChannelInboundHandlerAdapter() {
                    @Override public void channelRead(ChannelHandlerContext ctx, Object msg) {
                        if (((ByteBuf) msg).readableBytes()!=1 || recv.types[recv.received]!=msg.getClass())
                            throw new AssertionError();
                        recv.received++;
                        ctx.writeAndFlush(msg);
                        if (recv.received == N) recv.done.countDown();
                    }
                }).bind("127.0.0.1",0).sync().channel();
            long t = System.nanoTime();
            if (mode.equals("prime")) {
                Object obj = new Object();
                ResourceLeakDetector<Object> detector = ResourceLeakDetectorFactory.instance()
                    .newResourceLeakDetector(Object.class, 1);
                if (!detector.trackForcibly(obj).close(obj)) throw new AssertionError();
            }
            if (mode.equals("preload")) {
                Class.forName("io.netty.util.ResourceLeakDetector$DefaultResourceLeak");
                Class.forName("io.netty.util.ResourceLeakDetector$TraceRecord");
                Class.forName("io.netty.buffer.SimpleLeakAwareByteBuf");
            }
            long cost = System.nanoTime()-t;
            System.out.println(((InetSocketAddress)listener.localAddress()).getPort()+" "+cost);
            if (!recv.done.await(30,TimeUnit.SECONDS)) throw new AssertionError();
            StringBuilder s = new StringBuilder();
            for (int i=0;i<N;i++) s.append(recv.durations[i]).append(' ').append(recv.types[i].getSimpleName()).append('\n');
            System.out.print(s);
            listener.close().sync();
        } finally {
            worker.shutdownGracefully(0,1,TimeUnit.SECONDS);
            boss.shutdownGracefully(0,1,TimeUnit.SECONDS);
        }
    }
}
