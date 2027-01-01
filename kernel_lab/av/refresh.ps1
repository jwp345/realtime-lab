param([string]$Jdk=$env:JAVA_HOME,[switch]$BuildOnly)
$ErrorActionPreference='Stop'
$base='bin/av'
$cp="$base/classes;bin/au/lib/*;bin/at/annotations-26.0.2.jar"
$java="$Jdk/bin/java.exe"
$s=Get-Content "$base/guard/ResourceLeakDetector.java" -Raw
$s=$s.Replace('if (hint != null || newHead == null)', 'if (newHead == null)').Replace('private final String hintString;', 'private String hintString;')
$s=$s.Replace('newHead.next = prevHead;',@'
if (hint != null) {
                            newHead.hintString = hint instanceof ResourceLeakHint ?
                                    ((ResourceLeakHint) hint).toHintString() : hint.toString();
                        }
                        newHead.next = prevHead;
'@)
foreach ($arm in 'refresh','tail-refresh') {
    if ($BuildOnly -and $arm -eq 'tail-refresh') {return}
    if ($arm -eq 'tail-refresh') {
        $s=$s.Replace('boolean dropped;', 'int retries = -1; boolean dropped;').Replace('} while (!headUpdater.compareAndSet(this, oldHead, newHead));','retries++; } while (!headUpdater.compareAndSet(this, oldHead, newHead)); lab.Tail.done(hint, retries);')
    }
    $dir=(New-Item -ItemType Directory -Force "$base/$arm").FullName
    [IO.File]::WriteAllText("$dir/ResourceLeakDetector.java",$s.Replace("`r",""))
    & "$Jdk/bin/javac.exe" --release 8 -Xlint:-options -proc:none -cp $cp -d $dir "$dir/ResourceLeakDetector.java"
    if ($LASTEXITCODE) {throw 'compile'}
}
Get-Content "$base/tail.csv" -First 1 | Set-Content -Encoding ascii "$base/refresh-tail.csv"
Get-Content "$base/long.csv" -First 1 | Set-Content -Encoding ascii "$base/refresh.csv"
foreach ($fork in 1,2,3) {
    $lines=& $java -Xms512m -Xmx512m '-Dio.netty.leakDetection.level=advanced' '-Dio.netty.leakDetection.samplingInterval=128' '-Dio.netty.leakDetection.targetRecords=4' -cp "$base/tail-refresh;$cp" lab.Tail 4 unpooled shared 32 32768 $fork refresh
    if ($LASTEXITCODE) {throw 'tail'}
    $lines | Select-Object -Last 2 | Add-Content -Encoding ascii "$base/refresh-tail.csv"
    $arms=if($fork -eq 2){'refresh','original'}else{'original','refresh'}
    foreach ($arm in $arms) {
        $line=& $java -Xms512m -Xmx512m '-Dio.netty.leakDetection.level=advanced' '-Dio.netty.leakDetection.samplingInterval=128' '-Dio.netty.leakDetection.targetRecords=4' -cp "$base/$arm;$cp" lab.Replies 4 unpooled shared 32 65536 $fork $arm
        if ($LASTEXITCODE) {throw $arm}
        $line | Add-Content -Encoding ascii "$base/refresh.csv"
        $line
    }
}
