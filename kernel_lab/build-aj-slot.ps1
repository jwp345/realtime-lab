param([string]$Javac='javac',[string]$Netty='../../work/netty-pr')
$ErrorActionPreference='Stop'
$dir='bin/aj-slot'
New-Item -ItemType Directory -Force $dir,bin/aj-force | Out-Null
$rev='173ddd58ba3ed805f58bdf1933fc9c7f5b1a750e'
$channel=git -C $Netty show "${rev}:transport/src/main/java/io/netty/channel/nio/AbstractNioByteChannel.java"
if ($LASTEXITCODE) { throw 'Netty 4.1.142.Final source' }
($channel -join "`n").Replace('byteBuf = allocHandle.allocate(allocator);','lab.server.Slot.before(); byteBuf = allocHandle.allocate(allocator); lab.server.Slot.after();') | Set-Content -Encoding utf8NoBOM "$dir/AbstractNioByteChannel.java"
$pressure=Get-Content -Raw bin/aj/Pressure.java
$pressure.Replace('AJ.enter();','AJ.enter(); Slot.message(msg);') | Set-Content -Encoding utf8NoBOM "$dir/Pressure.java"
$aj=Get-Content -Raw kernel_lab/AJ.java
$aj.Replace('times[i+1] +','times[i+1] + Slot.suffix(i/2) +') | Set-Content -Encoding utf8NoBOM "$dir/AJ.java"
& $Javac --release 21 -cp 'bin/aj;server/build/install/server/lib/*' -d $dir kernel_lab/Slot.java "$dir/AJ.java" "$dir/AbstractNioByteChannel.java" "$dir/Pressure.java"
if ($LASTEXITCODE) { throw 'javac slot' }
$allocator=git -C $Netty show "${rev}:buffer/src/main/java/io/netty/buffer/AbstractByteBufAllocator.java"
if ($LASTEXITCODE) { throw 'Netty allocator' }
($allocator -join "`n").Replace('leak = AbstractByteBuf.leakDetector.track(buf);','leak = lab.server.Slot.force() ? AbstractByteBuf.leakDetector.trackForcibly(buf) : null;') | Set-Content -Encoding utf8NoBOM bin/aj-force/AbstractByteBufAllocator.java
& $Javac --release 21 -cp 'bin/aj-slot;server/build/install/server/lib/*' -d bin/aj-force bin/aj-force/AbstractByteBufAllocator.java
if ($LASTEXITCODE) { throw 'javac force' }
