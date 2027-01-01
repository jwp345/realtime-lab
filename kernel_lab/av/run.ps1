param([string]$Jdk=$env:JAVA_HOME,[int]$N=8192,[switch]$LongOnly,[switch]$BuildOnly)
$ErrorActionPreference='Stop'
$base='bin/av'
$cp="$base/classes;bin/au/lib/*;bin/at/annotations-26.0.2.jar"
$java="$Jdk/bin/java.exe"
$file='ResourceLeakDetector.java'
New-Item -ItemType Directory -Force "$base/classes" | Out-Null
New-Item -ItemType Directory -Force bin/au/lib | Out-Null
$hashes=@{
    common='89899df1c280adbc22199d1c3434275a76de449ca168dd4bb6c7d4c81305bf93'
    buffer='b87a94d774976f7e72bc4b4487343b5cdef992ff92364407e5559466414e2777'
    resolver='669ac9e6f4ffbad845f43fdf91a9a0bfde7ae25b38c937de689d6f15b0f089c6'
    transport='984bbce43cc44c5af00d74b67352d8876900460d7b9c1dde3e95325d0e57af44'
}
foreach ($mod in $hashes.Keys) {
    $jar="netty-$mod-4.2.22.Final.jar"
    if (!(Test-Path "bin/au/lib/$jar")) {
        Invoke-WebRequest "https://repo.maven.apache.org/maven2/io/netty/netty-$mod/4.2.22.Final/$jar" -OutFile "bin/au/lib/$jar"
    }
    if ((Get-FileHash "bin/au/lib/$jar").Hash -ne $hashes[$mod]) {throw $jar}
}
if (!(Test-Path "bin/at/original/$file")) {
    New-Item -ItemType Directory -Force bin/at/original | Out-Null
    Invoke-WebRequest "https://raw.githubusercontent.com/netty/netty/netty-4.2.22.Final/common/src/main/java/io/netty/util/$file" -OutFile "bin/at/original/$file"
}
if (!(Test-Path bin/at/annotations-26.0.2.jar)) {
    Invoke-WebRequest 'https://repo.maven.apache.org/maven2/org/jetbrains/annotations/26.0.2/annotations-26.0.2.jar' -OutFile bin/at/annotations-26.0.2.jar
}
if ((Get-FileHash bin/at/annotations-26.0.2.jar).Hash -ne '2037be378980d3ba9333e97955f3b2cde392aa124d04ca73ce2eee6657199297') {throw 'annotations'}
& "$Jdk/bin/javac.exe" -proc:none -cp $cp -d "$base/classes" kernel_lab/av/Replies.java
if ($LASTEXITCODE) {throw 'server'}
$src=[IO.File]::ReadAllText((Resolve-Path "bin/at/original/$file")).Replace("`r","")
$old='newHead = hint != null ? new TraceRecord(prevHead, hint) : new TraceRecord(prevHead);'
$new=@'
if (hint != null || newHead == null) {
                        newHead = hint != null ? new TraceRecord(prevHead, hint) : new TraceRecord(prevHead);
                    } else {
                        newHead.next = prevHead;
                        newHead.pos = prevHead.pos + 1;
                    }
'@
foreach ($arm in 'original','probe','guard','guardprobe') {
    $s=$src
    if ($arm -like 'guard*') {
        $s=$s.Replace('TraceRecord newHead;', 'TraceRecord newHead = null;').Replace($old,$new).Replace('private final TraceRecord next;', 'private TraceRecord next;').Replace('private final int pos;', 'private int pos;')
    }
    if ($arm -like '*probe') {
        $s=$s.Replace('!headUpdater.compareAndSet(this, oldHead, newHead)', '!lab.Replies.cas(headUpdater.compareAndSet(this, oldHead, newHead), hint)')
    }
    $dir=(New-Item -ItemType Directory -Force "$base/$arm").FullName
    [IO.File]::WriteAllText("$dir/$file",$s.Replace("`r",""))
    $hash=git hash-object "$dir/$file"
    if (($arm -eq 'original') -ne ($hash -eq '0705d4cb057c4998c9062b35a8b3e2193a486a6f')) {throw 'source'}
    & "$Jdk/bin/javac.exe" --release 8 -proc:none -cp $cp -d $dir "$dir/$file"
    if ($LASTEXITCODE) {throw 'compile'}
}
if ($BuildOnly) {return}
'fork,arm,loops,allocator,kind,batch,replies,elapsed_ns,allocated,cpu_ns,p99_batch_ns,plain_ok,plain_fail,hint_ok,hint_fail' | Set-Content -Encoding ascii "$base/long.csv"
foreach ($fork in 1,2,3) {
    $arms=if($fork -eq 1){'probe','guardprobe','guard','original'}elseif($fork -eq 2){'original','guard'}else{'guard','original'}
    foreach ($case in '4 pooled shared 32','4 unpooled shared 32','4 unpooled shared 1') {
        $params=$case.Split(' ')
        foreach ($arm in $arms) {
            $line=& $java -Xms512m -Xmx512m '-Dio.netty.leakDetection.level=advanced' '-Dio.netty.leakDetection.samplingInterval=128' '-Dio.netty.leakDetection.targetRecords=4' -cp "$base/$arm;$cp" lab.Replies @params 65536 $fork $arm
            if ($LASTEXITCODE) {throw "$arm $case"}
            $line | Add-Content -Encoding ascii "$base/long.csv"
            $line
        }
    }
}
if ($LongOnly) {return}
'fork,arm,loops,allocator,kind,batch,replies,elapsed_ns,allocated,cpu_ns,p99_batch_ns,plain_ok,plain_fail,hint_ok,hint_fail' | Set-Content -Encoding ascii "$base/results.csv"
foreach ($fork in 1,2,3) {
    $arms=if($fork -eq 1){'probe','original','guard'}elseif($fork -eq 2){'guard','original'}else{'original','guard'}
    foreach ($case in '4 pooled fresh 32','4 pooled miss 32','4 pooled local 32','4 pooled shared 32','4 unpooled shared 32','1 unpooled shared 32','4 unpooled shared 1') {
        $params=$case.Split(' ')
        foreach ($arm in $arms) {
            $line=& $java -Xms512m -Xmx512m '-Dio.netty.leakDetection.level=advanced' '-Dio.netty.leakDetection.samplingInterval=128' '-Dio.netty.leakDetection.targetRecords=4' -cp "$base/$arm;$cp" lab.Replies @params $N $fork $arm
            if ($LASTEXITCODE) {throw "$arm $case"}
            $line | Add-Content -Encoding ascii "$base/results.csv"
            $line
        }
    }
}
