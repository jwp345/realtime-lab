package lab.server;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.ByteBuf;
import io.netty.channel.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import java.util.concurrent.TimeUnit;

public final class Pressure extends ChannelInboundHandlerAdapter {
    static final int SIZE = 128 * 1024;

    static void log(String message) {
        System.out.println(System.currentTimeMillis() + " " + message);
    }

    public static void main(String[] args) throws Exception {
        var boss = new NioEventLoopGroup(1);
        var worker = new NioEventLoopGroup(1);
        try {
            var server = new ServerBootstrap().group(boss, worker)
                .channel(NioServerSocketChannel.class)
                .childOption(ChannelOption.SO_SNDBUF, 512 * 1024)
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
        ctx.flush();
        log("flush returned done=" + future.isDone());
    }
}
