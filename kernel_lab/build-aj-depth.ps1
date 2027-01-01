param([string]$Javac='javac',[string]$Netty='../../work/netty-pr')
$ErrorActionPreference='Stop'
$dir='bin/aj-depth'
New-Item -ItemType Directory -Force $dir | Out-Null
$rev='173ddd58ba3ed805f58bdf1933fc9c7f5b1a750e'
function Read-LabTransportSource([string]$name) {
    $src=git -C $Netty show "${rev}:transport/src/main/java/io/netty/channel/$name.java"
    if ($LASTEXITCODE) { throw 'Need Netty 4.1.142.Final source' }
    return $src -join "`n"
}
$loop=Read-LabTransportSource 'nio/NioEventLoop'
$loop=$loop.Replace('strategy = selectStrategy.calculateStrategy','lab.server.Depth.mark(0); strategy = selectStrategy.calculateStrategy')
$loop.Replace('selectCnt++;','lab.server.Depth.mark(1); selectCnt++;') | Set-Content -Encoding utf8NoBOM "$dir/NioEventLoop.java"
$socket=Read-LabTransportSource 'socket/nio/NioSocketChannel'
$socket=$socket.Replace('return byteBuf.writeBytes(javaChannel(), allocHandle.attemptedBytesRead());','lab.server.Depth.mark(2); int n = byteBuf.writeBytes(javaChannel(), allocHandle.attemptedBytesRead()); lab.server.Depth.mark(3); return n;')
$socket.Replace('final int localWrittenBytes = ch.write(buffer);','lab.server.Depth.mark(4); final int localWrittenBytes = ch.write(buffer); lab.server.Depth.mark(5);') | Set-Content -Encoding utf8NoBOM "$dir/NioSocketChannel.java"
$aj=Get-Content -Raw kernel_lab/AJ.java
$aj=$aj.Replace('void leave() { times[n++] = now();','void leave() { times[n++] = now(); Depth.finish();')
$aj.Replace('times[i+1] +','times[i+1] + Depth.suffix(i/2) +') | Set-Content -Encoding utf8NoBOM "$dir/AJ.java"
& $Javac --release 21 -cp 'server/build/install/server/lib/*' -d $dir kernel_lab/Depth.java "$dir/AJ.java" "$dir/NioEventLoop.java" "$dir/NioSocketChannel.java"
if ($LASTEXITCODE) { throw 'javac' }
