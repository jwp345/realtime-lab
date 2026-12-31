package lab.server;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.ByteBuf;
import io.netty.buffer.UnpooledByteBufAllocator;
import io.netty.channel.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import java.util.concurrent.TimeUnit;

public final class Pressure extends ChannelInboundHandlerAdapter {
    static final int SIZE = 128 * 1024;
    static final String TRIAL = System.getenv("TRIAL");

    static void log(String message) {
        System.out.println(System.currentTimeMillis() + " " + message);
    }

    public static void main(String[] args) throws Exception {
        var boss = new NioEventLoopGroup(1);
        var worker = new NioEventLoopGroup(1);
        try {
            if (System.getenv("MEASURE_RTT") != null) {
                new ServerBootstrap().group(boss, worker)
                    .channel(NioServerSocketChannel.class)
                    .childOption(ChannelOption.TCP_NODELAY, true)
                    .childHandler(new ChannelInboundHandlerAdapter() {
                        @Override public void channelRead(ChannelHandlerContext ctx, Object msg) {
                            ctx.writeAndFlush(msg);
                        }
                    }).bind("127.0.0.1", 9002).sync();
            }
            var server = new ServerBootstrap().group(boss, worker)
                .channel(NioServerSocketChannel.class)
                .childOption(ChannelOption.SO_SNDBUF, "03-A".equals(TRIAL) ? 512 * 1024 : 8192)
                .childHandler(new Pressure())
                .bind("127.0.0.1", 9001).sync().channel();
            log("READY");
            server.closeFuture().sync();
        } finally {
            boss.shutdownGracefully();
            worker.shutdownGracefully();
        }
    }

    @Override
    public void channelActive(ChannelHandlerContext ctx) {
        log("sndbuf=" + ctx.channel().config().getOption(ChannelOption.SO_SNDBUF));
        if ("03-C".equals(TRIAL) || "03-D".equals(TRIAL)) {
            new Producer(ctx).start();
            return;
        }
        ByteBuf data = ctx.alloc().directBuffer(SIZE).writeZero(SIZE);
        ChannelFuture future = ctx.write(data);
        log("queued done=" + future.isDone());
        future.addListener(f -> log("future success=" + f.isSuccess()));
        ctx.executor().schedule(() -> {
            var out = ctx.channel().unsafe().outboundBuffer();
            if (out != null) {
                log("done=" + future.isDone() + " writable=" + ctx.channel().isWritable()
                    + " pending=" + out.totalPendingWriteBytes()
                    + " progress=" + out.currentProgress()
                    + " remaining=" + (out.current() instanceof ByteBuf b ? b.readableBytes() : 0));
            }
        }, 800, TimeUnit.MILLISECONDS);
        ctx.flush();
        log("flush returned done=" + future.isDone());
    }

    // Dedicated allocator isolates the slow channel's payloads from pooled caches.
    static final class Producer implements Runnable {
        final UnpooledByteBufAllocator alloc = new UnpooledByteBufAllocator(true);
        final ChannelHandlerContext ctx;
        java.util.concurrent.ScheduledFuture<?> timer;
        int ticks, sent, completed;
        long peak, maxPending;

        Producer(ChannelHandlerContext ctx) { this.ctx = ctx; }

        void start() {
            timer = ctx.executor().scheduleAtFixedRate(this, 0, 1, TimeUnit.MILLISECONDS);
        }

        @Override public void run() {
            if (!ctx.channel().isActive()) {
                timer.cancel(false);
                return;
            }
            ticks++;
            if (!"03-D".equals(TRIAL) || ctx.channel().isWritable()) send();
            long bytes = alloc.metric().usedDirectMemory();
            long pending = ctx.channel().unsafe().outboundBuffer().totalPendingWriteBytes();
            peak = Math.max(peak, bytes);
            maxPending = Math.max(maxPending, pending);
            if (ticks % 500 == 0 || sent == 2000) {
                log("ticks=" + ticks + " sent=" + sent + " completed=" + completed
                    + " direct=" + bytes + " pending=" + pending);
            }
            if (sent == 2000) timer.cancel(false);
        }

        void send() {
            sent++;
            var buf = alloc.directBuffer(16384, 16384).writeZero(16384);
            ctx.writeAndFlush(buf).addListener(f -> {
                if (!f.isSuccess()) {
                    ctx.close();
                } else if (++completed == 2000) {
                    ctx.executor().execute(() -> {
                        log("drained=" + completed + " peakDirect=" + peak
                            + " maxPending=" + maxPending + " finalDirect=" + alloc.metric().usedDirectMemory());
                        ctx.close();
                    });
                }
            });
        }
    }

    @Override
    public void channelWritabilityChanged(ChannelHandlerContext ctx) {
        log("writable=" + ctx.channel().isWritable());
        ctx.fireChannelWritabilityChanged();
    }
}
