package lab.server;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.ByteBuf;
import io.netty.buffer.Unpooled;
import io.netty.channel.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;

public final class Main {
    public static void main(String[] args) throws Exception {
        var boss = new NioEventLoopGroup(1);
        var worker = new NioEventLoopGroup(1);
        try {
            var bootstrap = new ServerBootstrap().group(boss, worker)
                .channel(NioServerSocketChannel.class)
                .childHandler(new Probe(boss.next()));
            if (args.length == 1) {
                bootstrap.option(ChannelOption.SO_BACKLOG, Integer.parseInt(args[0]));
            }
            var server = bootstrap.bind("127.0.0.1", 9000).sync().channel();
            System.out.println("READY 127.0.0.1:9000");
            server.closeFuture().sync();
        } finally {
            boss.shutdownGracefully();
            worker.shutdownGracefully();
        }
    }

    // Single-byte protocol: 0 and 10 request a timed trial, all other bytes echo.
    @ChannelHandler.Sharable
    static final class Probe extends SimpleChannelInboundHandler<ByteBuf> {
        private final EventLoop boss;
        private final AtomicBoolean busy = new AtomicBoolean();

        Probe(EventLoop boss) { this.boss = boss; }

        @Override
        public void channelActive(ChannelHandlerContext ctx) {
            System.out.println("Worker active: " + ctx.channel().remoteAddress());
            ctx.fireChannelActive();
        }

        @Override
        protected void channelRead0(ChannelHandlerContext ctx, ByteBuf msg) {
            while (msg.isReadable()) {
                int b = msg.readUnsignedByte();
                if (b != 0 && b != 10) {
                    reply(ctx, b);
                } else if (busy.compareAndSet(false, true)) {
                    boss.execute(() -> pause(ctx, b));
                } else {
                    reply(ctx, 255);
                }
            }
        }

        private void pause(ChannelHandlerContext ctx, int seconds) {
            long start = System.nanoTime();
            try {
                // The existing connection's worker can flush while the boss sleeps.
                reply(ctx, seconds);
                TimeUnit.SECONDS.sleep(seconds);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            } finally {
                busy.set(false);
                System.out.printf("Boss task: %d ms%n", (System.nanoTime() - start) / 1_000_000);
            }
        }

        private void reply(ChannelHandlerContext ctx, int value) {
            ctx.writeAndFlush(Unpooled.buffer(1).writeByte(value));
        }
    }
}
