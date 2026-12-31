package lab.server;

import io.netty.channel.embedded.EmbeddedChannel;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertTrue;

class NettySetupTest {
    @Test
    void createsAnInMemoryChannel() {
        var channel = new EmbeddedChannel();
        try {
            assertTrue(channel.isActive());
        } finally {
            channel.finishAndReleaseAll();
        }
    }
}
