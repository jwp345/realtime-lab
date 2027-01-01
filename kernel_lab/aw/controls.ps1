param([string]$Jdk=$env:JAVA_HOME)
$ErrorActionPreference='Stop'
$base='bin/aw'
$java="$Jdk/bin/java.exe"
$cp="$base/classes;bin/au/lib/*;bin/at/annotations-26.0.2.jar"
$root="$base/experiment"
Get-Content "$root/runs.csv" -First 1 | Set-Content -Encoding ascii "$root/controls.csv"
$seq=0
# New JVMs. Reuse the balanced order of three secondary cases.
foreach ($p in (Import-Csv "$root/plan.csv")) {
    if ($p.scenario -notin 'narrow','miss','natural') {continue}
    $case=if ($p.scenario -eq 'narrow'){'aa'}else{$p.scenario}
    $kind=if ($case -eq 'aa'){'shared'}else{$case}
    $windows=if ($case -eq 'miss'){12}else{4}
    $arms=if ($p.first -eq 'original'){'original','refresh'}else{'refresh','original'}
    foreach ($arm in $arms) {
        $seq++
        # The second label in aa deliberately loads the identical original class.
        $variant=if ($case -eq 'aa'){'original'}else{$arm}
        $rows=& $java -Xms512m -Xmx512m -XX:+UseG1GC -XX:ActiveProcessorCount=12 '-Dio.netty.leakDetection.level=advanced' '-Dio.netty.leakDetection.samplingInterval=128' '-Dio.netty.leakDetection.targetRecords=4' -cp "$base/$variant;$cp" lab.Audit $kind $arm $($p.pair) $windows
        if($LASTEXITCODE -ne 0 -or $rows.Length -ne $windows){throw "$case $arm"}
        foreach($row in $rows) {"$seq,$case,4095,$row" | Add-Content -Encoding ascii "$root/controls.csv"}
        "$seq $case $arm"
    }
}
