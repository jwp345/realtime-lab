param([string]$Jdk=$env:JAVA_HOME)
$ErrorActionPreference='Stop'
$base='bin/aw'
$java="$Jdk/bin/java.exe"
$cp="bin/au/lib/*;bin/at/annotations-26.0.2.jar"
$dir=(New-Item -ItemType Directory -Force "$base/bare").FullName
$s=Get-Content kernel_lab/aw/Audit.java -Raw
$s=$s.Replace('long t=System.nanoTime();','').Replace('times[i]=System.nanoTime()-t;','')
$s=$s.Replace('long[] from=counters(workers);','long[] from=new long[2];').Replace('long[] to=counters(workers);','drain(workers); long[] to=new long[2];')
$s=$s.Replace('long[] gc=snapshot();','long[] gc=new long[3];').Replace('long[] end=snapshot();','long[] end=new long[3];')
$s=$s.Replace('    static long[] counters(',@'
    static void drain(EventLoopGroup workers) throws Exception {
        for(var loop:workers) loop.submit(()->{}).sync();
    }
    static long[] counters(
'@)
[IO.File]::WriteAllText("$dir/Audit.java",$s)
& "$Jdk/bin/javac.exe" -proc:none -cp $cp -d $dir "$dir/Audit.java"
if ($LASTEXITCODE) {throw 'compile'}
$root="$base/experiment"
Get-Content "$root/runs.csv" -First 1 | Set-Content -Encoding ascii "$root/overhead.csv"
$seq=0
$orders='std probe bare','bare std probe','probe bare std','std bare probe','probe std bare','bare probe std'
foreach($pair in 1..6) {
    $arms=if($pair%2){'original','refresh'}else{'refresh','original'}
    foreach($arm in $arms) {
        foreach($mode in $orders[$pair-1].Split(' ')) {
            $seq++
            $variant=if($mode -eq 'probe'){"$arm-probe"}else{$arm}
            $classes=if($mode -eq 'bare'){'bare'}else{'classes'}
            $rows=& $java -Xms512m -Xmx512m -XX:+UseG1GC -XX:ActiveProcessorCount=12 '-Dio.netty.leakDetection.level=advanced' '-Dio.netty.leakDetection.samplingInterval=128' '-Dio.netty.leakDetection.targetRecords=4' -cp "$base/$variant;$base/$classes;$cp" lab.Audit shared $arm $pair 2
            if($LASTEXITCODE -ne 0 -or $rows.Length -ne 2){throw "$arm $mode"}
            foreach($row in $rows) {"$seq,$mode,4095,$row" | Add-Content -Encoding ascii "$root/overhead.csv"}
            "$seq $mode $arm"
        }
    }
}
