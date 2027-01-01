param([string]$Jdk=$env:JAVA_HOME,[switch]$Smoke,[switch]$LateNarrow)
$ErrorActionPreference='Stop'
$base='bin/aw'
$java="$Jdk/bin/java.exe"
$cp="$base/classes;bin/au/lib/*;bin/at/annotations-26.0.2.jar"
$src='ResourceLeakDetector.java'
$null=New-Item -ItemType Directory -Force "$base/classes"
& "$Jdk/bin/javac.exe" -proc:none -cp $cp -d "$base/classes" kernel_lab/aw/Audit.java
if ($LASTEXITCODE) {throw 'harness'}
foreach($arm in 'original','refresh') {
    $file="bin/av/$arm/$src"
    $expected=if($arm -eq 'original'){'0705d4cb057c4998c9062b35a8b3e2193a486a6f'}else{'6c86936eb27142a8f6d81a495ac86a816cb37044'}
    if ((git hash-object $file) -ne $expected) {throw $file}
    $s=Get-Content -Raw $file
    foreach($variant in $arm,"$arm-probe") {
        $dir=(New-Item -ItemType Directory -Force "$base/$variant").FullName
        if ($variant -like '*-probe') {
            $s=$s.Replace('!headUpdater.compareAndSet(this, oldHead, newHead)', '!lab.Audit.cas(headUpdater.compareAndSet(this, oldHead, newHead), hint)')
        }
        [IO.File]::WriteAllText("$dir/$src",$s)
        & "$Jdk/bin/javac.exe" --release 8 -Xlint:-options -proc:none -cp $cp -d $dir "$dir/$src"
        if ($LASTEXITCODE) {throw 'compile'}
    }
}
$seed=317041
$rng=[Random]::new($seed)
$plan=foreach($case in 'shared','probe','natural','local','pooled','narrow','large','miss') {
    $n=if($case -eq 'shared'){12}else{6}
    $order=1..$n | Sort-Object {$rng.Next()}
    foreach($pair in 1..$n) {
        [PSCustomObject]@{scenario=$case;pair=$pair;first=if($order[$pair-1] -le ($n/2)){'original'}else{'refresh'};sort=$rng.Next()}
    }
}
$plan=$plan | Sort-Object sort
if($Smoke){$plan=$plan | Where-Object {$_.scenario -in 'narrow','large','probe','natural' -and $_.pair -eq 1}}
$root=if($Smoke){"$base/smoke"}else{"$base/experiment"}
if ($LateNarrow) {
    $plan=$plan | Where-Object {$_.scenario -eq 'narrow'}
    $root="$base/narrow"
}
$null=New-Item -ItemType Directory -Force $root
$plan | Export-Csv -NoTypeInformation "$root/plan.csv"
'sequence,case,mask,arm,pair,kind,phase,sampled,replies,elapsed_ns,bytes,cpu_ns,p99_ns,gcs,gc_ms,jit_ms,plain_ok,plain_fail,hint_ok,hint_fail,max_ns' | Set-Content -Encoding ascii "$root/runs.csv"
$seq=0
foreach($p in $plan) {
    $case=$p.scenario
    $kind=if($case -in 'narrow','large','probe'){'shared'}else{$case}
    $mask=if($case -eq 'narrow'){5}else{4095}
    $windows=if($case -eq 'shared'){8}elseif($case -in 'large','natural'){1}else{2}
    if ($LateNarrow) {$windows=8}
    $opts=if($case -eq 'large'){'-Xms2560m -Xmx2560m -Xmn2048m'}else{'-Xms512m -Xmx512m'}
    $arms=if($p.first -eq 'original'){'original','refresh'}else{'refresh','original'}
    foreach($arm in $arms) {
        $seq++
        $variant=if($case -eq 'probe'){"$arm-probe"}else{$arm}
        $info=[Diagnostics.ProcessStartInfo]::new()
        $info.FileName=$java
        $info.WorkingDirectory=(Get-Location).Path
        $info.UseShellExecute=$false
        $info.CreateNoWindow=$true
        $info.RedirectStandardOutput=$true
        $info.Arguments="$opts -XX:+UseG1GC -XX:ActiveProcessorCount=12 -Dio.netty.leakDetection.level=advanced -Dio.netty.leakDetection.samplingInterval=128 -Dio.netty.leakDetection.targetRecords=4 -cp $base/$variant;$cp lab.Audit $kind $arm $($p.pair) $windows"
        $proc=[Diagnostics.Process]::Start($info)
        $proc.ProcessorAffinity=[IntPtr]$mask
        if ($proc.ProcessorAffinity.ToInt64() -ne $mask) {throw 'affinity'}
        $rows=$proc.StandardOutput.ReadToEnd().Trim().Split("`n")
        $proc.WaitForExit()
        if($proc.ExitCode -ne 0 -or $rows.Length -ne $windows) {throw "$seq $case $arm"}
        $proc.Dispose()
        foreach($row in $rows) {"$seq,$case,$mask,$($row.Trim())" | Add-Content -Encoding ascii "$root/runs.csv"}
        "$seq $case $arm"
    }
}
