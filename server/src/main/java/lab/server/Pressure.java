package lab.server;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.ByteBuf;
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

    @Override
    public void channelWritabilityChanged(ChannelHandlerContext ctx) {
        log("writable=" + ctx.channel().isWritable());
        ctx.fireChannelWritabilityChanged();
    }
}
