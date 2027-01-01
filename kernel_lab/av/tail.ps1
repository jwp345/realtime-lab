param([string]$Jdk=$env:JAVA_HOME)
$ErrorActionPreference='Stop'
$base='bin/av'
$cp="$base/classes;bin/au/lib/*;bin/at/annotations-26.0.2.jar"
$java="$Jdk/bin/java.exe"
& "$Jdk/bin/javac.exe" -proc:none -cp $cp -d "$base/classes" kernel_lab/av/Tail.java
if ($LASTEXITCODE) {throw 'compile'}
foreach ($arm in 'original','guard','full') {
    $from=if ($arm -eq 'original'){'original'}else{'guard'}
    $s=Get-Content "$base/$from/ResourceLeakDetector.java" -Raw
    if ($arm -eq 'full') {$s=$s.Replace('if (hint != null || newHead == null)', 'if (newHead == null)')}
    $s=$s.Replace('boolean dropped;', 'int retries = -1; boolean dropped;').Replace('} while (!headUpdater.compareAndSet(this, oldHead, newHead));','retries++; } while (!headUpdater.compareAndSet(this, oldHead, newHead)); lab.Tail.done(hint, retries);')
    $dir=(New-Item -ItemType Directory -Force "$base/tail-$arm").FullName
    [IO.File]::WriteAllText("$dir/ResourceLeakDetector.java",$s)
    & "$Jdk/bin/javac.exe" --release 8 -Xlint:-options -proc:none -cp $cp -d $dir "$dir/ResourceLeakDetector.java"
    if ($LASTEXITCODE) {throw 'compile'}
}
'type,fork,arm,hint,calls,retries,p99,max,ge8,ge32,ge128' | Set-Content -Encoding ascii "$base/tail.csv"
foreach ($fork in 1,2,3) {
    $arms=if($fork -eq 1){'original','guard','full'}elseif($fork -eq 2){'guard','full','original'}else{'full','original','guard'}
    foreach ($arm in $arms) {
        $lines=& $java -Xms512m -Xmx512m '-Dio.netty.leakDetection.level=advanced' '-Dio.netty.leakDetection.samplingInterval=128' '-Dio.netty.leakDetection.targetRecords=4' -cp "$base/tail-$arm;$cp" lab.Tail 4 unpooled shared 32 32768 $fork $arm
        if ($LASTEXITCODE) {throw "$arm"}
        $lines | Select-Object -Last 2 | Add-Content -Encoding ascii "$base/tail.csv"
        $lines | Select-Object -Last 2
    }
}
