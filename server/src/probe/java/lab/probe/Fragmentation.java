package lab.probe;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.ByteBuf;
import io.netty.buffer.UnpooledByteBufAllocator;
import io.netty.channel.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import java.lang.instrument.Instrumentation;
import java.lang.reflect.Field;
import java.util.concurrent.TimeUnit;
import org.openjdk.jol.info.ClassLayout;

// Single-use lab server. All outbound buffer access stays on its EventLoop.
public final class Fragmentation extends ChannelInboundHandlerAdapter {
    static final int TOTAL = 128 * 1024;
    static final int COST = Integer.getInteger("io.netty.transport.outboundBufferEntrySizeOverhead", 96);
    static Instrumentation agent;
    final UnpooledByteBufAllocator alloc = new UnpooledByteBufAllocator(true);
    final int chunk;
    int completed;
    int firstBlocked;
    long releasedAtCallback = -1;
    long pendingAtCallback = -1;

    public static void premain(String args, Instrumentation inst) { agent = inst; }
    Fragmentation(int chunk) { this.chunk = chunk; }

    public static void main(String[] args) throws Exception {
        int chunk = Integer.parseInt(args[0]);
        if (chunk < 32 || TOTAL % chunk != 0) throw new IllegalArgumentException();
        if (args.length > 1) {
            var layout = ClassLayout.parseClass(Class.forName("io.netty.channel.ChannelOutboundBuffer$Entry"));
            System.out.println(layout.toPrintable());
        }
        var boss = new NioEventLoopGroup(1);
        var worker = new NioEventLoopGroup(1);
        try {
            var server = new ServerBootstrap().group(boss, worker)
                .channel(NioServerSocketChannel.class)
                .childOption(ChannelOption.SO_SNDBUF, 8192)
                .childHandler(new Fragmentation(chunk))
                .bind("127.0.0.1", 9001).sync().channel();
            System.out.printf("READY chunk=%d cost=%d%n", chunk, COST);
            server.closeFuture().sync();
        } finally {
            boss.shutdownGracefully();
            worker.shutdownGracefully();
        }
    }

    @Override public void channelActive(ChannelHandlerContext ctx) throws Exception {
        var out = ctx.channel().unsafe().outboundBuffer();
        for (int i = 1; i <= TOTAL / chunk; i++) {
            var buf = alloc.directBuffer(chunk, chunk).writeZero(chunk);
            ctx.write(buf).addListener(f -> {
                if (!f.isSuccess()) throw new IllegalStateException(f.cause());
                if (++completed == TOTAL / chunk) {
                    releasedAtCallback = alloc.metric().usedDirectMemory();
                    pendingAtCallback = out.totalPendingWriteBytes();
                    ctx.executor().execute(() -> {
                        System.out.printf("lastCallback direct=%d pending=%d%n", releasedAtCallback, pendingAtCallback);
                        snapshot("drained", out);
                    });
                }
            });
            if (!ctx.channel().isWritable() && firstBlocked == 0) firstBlocked = i;
        }
        Field field = ChannelOutboundBuffer.class.getDeclaredField("unflushedEntry");
        field.setAccessible(true);
        System.out.printf("entryShallow=%d firstUnwritable=%d sndbuf=%d%n",
            agent.getObjectSize(field.get(out)), firstBlocked, ctx.channel().config().getOption(ChannelOption.SO_SNDBUF));
        snapshot("queued", out);
        ctx.flush();
        ctx.executor().schedule(() -> snapshot("stalled", out), 800, TimeUnit.MILLISECONDS);
    }

    void snapshot(String phase, ChannelOutboundBuffer out) {
        int left = TOTAL / chunk - completed;
        long partial = out.current() instanceof ByteBuf b ? b.readerIndex() : 0;
        long unread = TOTAL;
        if (!phase.equals("queued")) {
            long[] sum = {0};
            try {
                out.forEachFlushedMessage(msg -> {
                    sum[0] += ((ByteBuf) msg).readableBytes();
                    return true;
                });
            } catch (Exception e) {
                throw new IllegalStateException(e);
            }
            unread = sum[0];
            if (left != out.size()) throw new AssertionError("entry count");
        }
        long direct = alloc.metric().usedDirectMemory();
        long pending = out.totalPendingWriteBytes();
        System.out.printf("%s completed=%d entries=%d progress=%d unread=%d direct=%d pending=%d%n",
            phase, completed, left, out.currentProgress(), unread, direct, pending);
        if (phase.equals("stalled") && (completed == TOTAL / chunk || direct == 0))
            throw new AssertionError("no stall");
        if (phase.equals("drained") && (releasedAtCallback != 0 || pendingAtCallback != chunk + COST))
            throw new AssertionError("unexpected listener ordering");
        if (partial != out.currentProgress() || direct != (long) left * chunk || direct - partial != unread ||
            pending != direct + (long) left * COST || firstBlocked != 65536 / (chunk + COST) + 1) {
            throw new AssertionError("accounting mismatch");
        }
        System.out.println("verified " + phase);
    }
}
