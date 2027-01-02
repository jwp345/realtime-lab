param([string]$Jdk=$env:JAVA_HOME)
$ErrorActionPreference='Stop'
$root=(Get-Location).Path
$dir=(New-Item -ItemType Directory -Force bin/ay/writers).FullName
$libs="$root/bin/ay/*;$root/bin/au/lib/*"
& "$Jdk/bin/javac.exe" -cp $libs -processor org.openjdk.jcstress.infra.processors.JCStressTestProcessor -d "$dir/classes" kernel_lab/ay/Races.java
if ($LASTEXITCODE) {throw 'compile'}
Push-Location $dir
try {
    'pair,order,arm,a1b1lastA,a1b1lastB,a1b2,a2b1' | Set-Content -Encoding ascii writers.csv
    foreach($pair in 1..4) {
        $arms=if($pair -in 1,4){'original','refresh'}else{'refresh','original'}
        $order=0
        foreach($arm in $arms) {
            $order++
            & "$Jdk/bin/java.exe" -cp "$dir/classes;$root/bin/av/$arm;$libs" org.openjdk.jcstress.Main -m quick -af NONE -sc false -f 1 -c 4 -iters 5 -time 300 -jvmArgs '-Xmx256m -Dio.netty.leakDetection.trackClose=true' -t '.*Writers' -r report -v > "$pair-$arm.txt"
            if($LASTEXITCODE) {throw 'Writers'}
            $tail=((Get-Content "$pair-$arm.txt" -Raw) -split 'RUN RESULTS:')[-1]
            $counts=foreach ($key in '1, 1, 1','1, 1, 2','1, 2, 2','2, 1, 1') {
                if($tail -notmatch "$key\s+([0-9,]+)\s+") {throw 'missing outcome'}
                $Matches[1].Replace(',','')
            }
            "$pair,$order,$arm,$($counts -join ',')" | Add-Content -Encoding ascii writers.csv
        }
    }
} finally {Pop-Location}
