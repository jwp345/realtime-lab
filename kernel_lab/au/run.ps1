param([string]$Jdk=$env:JAVA_HOME)
$ErrorActionPreference='Stop'
$java=Join-Path $Jdk 'bin/java.exe'
$exp='java.base/jdk.internal.org.objectweb.asm=ALL-UNNAMED'
$base='bin/au'
$cp="$base/classes;$base/lib/*"
New-Item -Type Directory -Force "$base/lib" | Out-Null
$hashes=@{
    common='89899df1c280adbc22199d1c3434275a76de449ca168dd4bb6c7d4c81305bf93'
    buffer='b87a94d774976f7e72bc4b4487343b5cdef992ff92364407e5559466414e2777'
    resolver='669ac9e6f4ffbad845f43fdf91a9a0bfde7ae25b38c937de689d6f15b0f089c6'
    transport='984bbce43cc44c5af00d74b67352d8876900460d7b9c1dde3e95325d0e57af44'
}
foreach ($mod in $hashes.Keys) {
    $file="netty-$mod-4.2.22.Final.jar"
    $dest="$base/lib/$file"
    if (Test-Path "bin/anlibs/$file") { Copy-Item "bin/anlibs/$file" $dest }
    if (!(Test-Path $dest)) {
        Invoke-WebRequest "https://repo.maven.apache.org/maven2/io/netty/netty-$mod/4.2.22.Final/$file" -OutFile $dest
    }
    if ((Get-FileHash $dest).Hash -ne $hashes[$mod]) { throw $file }
}
& "$Jdk/bin/javac.exe" --add-exports $exp -cp $cp -d "$base/classes" kernel_lab/au/*.java
if ($LASTEXITCODE) {throw 'compile'}
& $java --add-exports $exp -cp $cp lab.Probe "$base/patch"
if ($LASTEXITCODE) {throw 'probe'}
$output="$base/runs.csv"
'fork,level,loops,producer,allocator,messages,threads,ok1_3,fail1_3,ok4_7,fail4_7,ok8plus,fail8plus' | Set-Content -Encoding ascii $output
foreach ($fork in 1,2,3) {
    foreach ($mode in 'simple','advanced','paranoid') {
        $n=if($mode -eq 'advanced'){16384}else{4096}
        foreach ($allocator in 'pooled','unpooled') {
            foreach ($case in '1 inside','4 inside','4 outside') {
                $loops,$producer=$case.Split(' ')
                $line=& $java -Xmx512m "-Dio.netty.leakDetection.level=$mode" '-Dio.netty.leakDetection.targetRecords=4' '-Dio.netty.leakDetection.samplingInterval=128' -cp "$base/patch;$cp" lab.Broadcast $loops $producer $allocator $n $fork
                if ($LASTEXITCODE) {throw "$mode $case $allocator"}
                $line | Add-Content -Encoding ascii $output
                $line
            }
        }
    }
}
& "$Jdk/bin/javac.exe" --add-exports $exp -cp $cp -d "$base/diagclasses" kernel_lab/au/*.java
if ($LASTEXITCODE) {throw 'compile'}
$diagcp="$base/diagclasses;$base/lib/*"
& $java --add-exports $exp -cp $diagcp lab.Probe "$base/diag" identify
if ($LASTEXITCODE) {throw 'probe'}
foreach ($mode in 'advanced','paranoid') {
    $n=if($mode -eq 'advanced'){16384}else{4096}
    foreach ($allocator in 'pooled','unpooled') {
        & $java -Xmx512m '-Ddiag=true' "-Dio.netty.leakDetection.level=$mode" '-Dio.netty.leakDetection.targetRecords=4' '-Dio.netty.leakDetection.samplingInterval=128' -cp "$base/diag;$diagcp" lab.Broadcast 4 inside $allocator $n diag | Set-Content -Encoding ascii "$base/$mode-$allocator.txt"
        if ($LASTEXITCODE) {throw 'diagnostic'}
    }
}
