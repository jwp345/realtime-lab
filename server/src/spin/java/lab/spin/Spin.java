package lab.spin;

import io.netty.bootstrap.Bootstrap;
import io.netty.channel.*;
import io.netty.channel.epoll.EpollEventLoopGroup;
import io.netty.channel.epoll.EpollSocketChannel;
import io.netty.channel.nio.AbstractNioMessageChannel;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioSocketChannel;
import io.netty.util.AbstractReferenceCounted;
import io.netty.util.Version;
import java.io.IOException;
import java.net.*;
import java.nio.ByteBuffer;
import java.nio.channels.DatagramChannel;
import java.nio.channels.SelectionKey;
import java.nio.channels.WritableByteChannel;
import java.util.List;
import java.util.concurrent.TimeUnit;

@SuppressWarnings("deprecation")
public final class Spin {
    private static final InetAddress LOOP = InetAddress.getLoopbackAddress();

    // A real TCP write of one byte per successful transfer. Inject at most one zero.
    static final class Region extends AbstractReferenceCounted implements FileRegion {
        final int zeroAt;
        int sent, calls;
        Region(int zeroAt) { this.zeroAt = zeroAt; }
        public long transferTo(WritableByteChannel target, long position) throws IOException {
            if (position != sent) throw new AssertionError(position);
            if (++calls == zeroAt) return 0;
            int n = target.write(ByteBuffer.wrap(new byte[] {(byte) (sent + 1)}));
            if (n != 1) throw new IOException("unexpected socket result " + n);
            sent += n;
            return n;
        }
        public long count() { return 5; }
        public long position() { return 0; }
        public long transferred() { return sent; }
        public long transfered() { return sent; }
        public Region retain() { super.retain(); return this; }
        public Region retain(int n) { super.retain(n); return this; }
        public Region touch() { return this; }
        public Region touch(Object hint) { return this; }
        protected void deallocate() { }
    }

    static void stream(EventLoopGroup group, Class<? extends Channel> type,
                       int spin, int zeroAt) throws Exception {
        try (ServerSocket server = new ServerSocket(0, 1, LOOP)) {
            server.setSoTimeout(3000);
            Channel c = new Bootstrap().group(group).channel(type)
                .handler(new ChannelInboundHandlerAdapter()).connect(server.getLocalSocketAddress()).sync().channel();
            try (Socket peer = server.accept()) {
                peer.setSoTimeout(3000);
                Region r = new Region(zeroAt);
                ChannelFuture done = c.eventLoop().submit(() -> {
                    c.config().setWriteSpinCount(spin);
                    ChannelFuture f = c.writeAndFlush(r);
                    // Snapshot before the EventLoop can process any rescheduled task.
                    int calls = Math.min(spin, zeroAt == 0 ? 5 : zeroAt);
                    int sent = calls - (zeroAt > 0 && zeroAt <= calls ? 1 : 0);
                    if (r.calls != calls || r.sent != sent || f.isDone() != (sent == 5))
                        throw new AssertionError(r.calls + "/" + r.sent);
                    System.out.printf("%s spin=%d zeroAt=%d firstCalls=%d firstBytes=%d done=%s%n",
                        type.getSimpleName(), spin, zeroAt, r.calls, r.sent, f.isDone());
                    return f;
                }).get(4, TimeUnit.SECONDS);
                if (!done.await(4, TimeUnit.SECONDS) || !done.isSuccess()) throw new AssertionError(done.cause());
                for (int i = 1; i <= 5; i++)
                    if (peer.getInputStream().read() != i) throw new AssertionError("payload");
            } finally {
                c.close().sync();
            }
        }
    }

    // Retain Netty's message write loop. Only the per-message outcome is scripted.
    static final class Messages extends AbstractNioMessageChannel {
        final ChannelConfig config = new DefaultChannelConfig(this);
        int calls;
        Messages() throws IOException {
            super(null, DatagramChannel.open().bind(new InetSocketAddress(LOOP, 0)), SelectionKey.OP_READ);
        }
        public ChannelConfig config() { return config; }
        public ChannelMetadata metadata() { return new ChannelMetadata(false); }
        public boolean isActive() { return isOpen(); }
        protected SocketAddress localAddress0() { return null; }
        protected SocketAddress remoteAddress0() { return null; }
        protected void doBind(SocketAddress a) { throw new UnsupportedOperationException(); }
        protected boolean doConnect(SocketAddress r, SocketAddress l) { throw new UnsupportedOperationException(); }
        protected void doFinishConnect() { throw new UnsupportedOperationException(); }
        protected void doDisconnect() throws Exception { doClose(); }
        protected void doClose() throws Exception { super.doClose(); javaChannel().close(); }
        protected int doReadMessages(List<Object> list) { return 0; }
        protected boolean doWriteMessage(Object msg, ChannelOutboundBuffer out) { return ++calls % 3 == 0; }
    }

    static void message(EventLoopGroup group, int spin) throws Exception {
        Messages c = new Messages();
        group.register(c).sync();
        try {
            ChannelFuture done = c.eventLoop().submit(() -> {
                c.config().setWriteSpinCount(spin);
                ChannelFuture a = c.write("a");
                ChannelFuture b = c.writeAndFlush("b");
                int expected = spin < 3 ? spin : 6;
                if (c.calls != expected || a.isSuccess() != (spin >= 3) || b.isSuccess() != (spin >= 3))
                    throw new AssertionError(c.calls);
                System.out.printf("NioMessageFixture spin=%d firstCalls=%d done=%s%n", spin, c.calls, b.isSuccess());
                return b;
            }).get(4, TimeUnit.SECONDS);
            if (!done.await(4, TimeUnit.SECONDS) || !done.isSuccess() || c.calls != 6)
                throw new AssertionError(done.cause());
        } finally {
            c.close().sync();
        }
    }

    public static void main(String[] args) throws Exception {
        System.out.println("transport=" + Version.identify().get("netty-transport").artifactVersion()
            + " java=" + Runtime.version());
        var nio = new NioEventLoopGroup(1);
        var epoll = new EpollEventLoopGroup(1);
        try {
            for (var type : List.<Class<? extends Channel>>of(NioSocketChannel.class, EpollSocketChannel.class)) {
                EventLoopGroup group = type == NioSocketChannel.class ? nio : epoll;
                for (int spin : new int[] {1, 3, 5, 16}) stream(group, type, spin, 0);
                for (int zero : new int[] {1, 3}) stream(group, type, 16, zero);
            }
            for (int spin : new int[] {1, 2, 3, 16}) message(nio, spin);
            System.out.println("PASS 12 TCP payloads and 4 message loop cases");
        } finally {
            nio.shutdownGracefully(0, 2, TimeUnit.SECONDS).sync();
            epoll.shutdownGracefully(0, 2, TimeUnit.SECONDS).sync();
        }
    }
}
