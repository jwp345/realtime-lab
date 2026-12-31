package lab.probe;

import io.netty.channel.*;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioSocketChannel;
import java.net.InetSocketAddress;
import java.nio.channels.SelectionKey;
import java.nio.channels.ServerSocketChannel;
import java.nio.channels.SocketChannel;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.TimeUnit;

// One accepted TCP connection. Delegate the entire write loop to Netty.
public final class WriteReadiness extends NioSocketChannel {
    private final List<String> timeline = new ArrayList<>();
    private int round;

    private WriteReadiness(SocketChannel socket) {
        super(socket);
    }

    private void mark(String event) {
        var time = Instant.now();
        var out = unsafe().outboundBuffer();
        if (out == null) return;
        boolean interest = (selectionKey().interestOps() & SelectionKey.OP_WRITE) != 0;
        timeline.add((time.getEpochSecond() * 1_000_000 + time.getNano() / 1000)
            + " " + event + " opWrite=" + interest + " writable=" + isWritable()
            + " pending=" + out.totalPendingWriteBytes() + " progress=" + out.currentProgress());
    }

    @Override protected void doWrite(ChannelOutboundBuffer out) throws Exception {
        int id = ++round;
        boolean ready = StackWalker.getInstance().walk(frames ->
            frames.anyMatch(f -> f.getMethodName().equals("forceFlush")));
        mark("enter#" + id + (ready ? "/forceFlush" : "/flush"));
        super.doWrite(out);
        mark("exit#" + id);
    }

    public static void main(String[] args) throws Exception {
        int spin = Integer.parseInt(args[0]);
        int bytes = Integer.parseInt(args[1]);
        var worker = new NioEventLoopGroup(1);
        try (var server = ServerSocketChannel.open()) {
            server.bind(new InetSocketAddress("127.0.0.1", 9001));
            System.out.println("probe READY");
            var channel = new WriteReadiness(server.accept());
            channel.config().setSendBufferSize(8192);
            channel.config().setWriteSpinCount(spin);
            channel.pipeline().addLast(new ChannelInboundHandlerAdapter() {
                @Override public void channelActive(ChannelHandlerContext ctx) {
                    // Wait until OP_READ is installed and the selector has polled.
                    ctx.executor().schedule(() -> {
                        channel.mark("before");
                        var promise = ctx.newPromise();
                        promise.addListener(f -> channel.mark("success=" + f.isSuccess()));
                        ctx.writeAndFlush(ctx.alloc().directBuffer(bytes).writeZero(bytes), promise);
                        channel.mark("returned");
                        ctx.executor().execute(() -> channel.mark("nextTask"));
                    }, 50, TimeUnit.MILLISECONDS);
                }
                @Override public void channelWritabilityChanged(ChannelHandlerContext ctx) {
                    channel.mark("writabilityChanged");
                    ctx.fireChannelWritabilityChanged();
                }
            });
            worker.register(channel).sync();
            if (!channel.closeFuture().await(12, TimeUnit.SECONDS))
                throw new IllegalStateException("client did not close");
            channel.timeline.forEach(System.out::println);
        } finally {
            worker.shutdownGracefully(0, 2, TimeUnit.SECONDS).sync();
        }
    }
}
