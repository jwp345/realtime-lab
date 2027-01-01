param([string]$Jdk=$env:JAVA_HOME)
$ErrorActionPreference='Stop'
$base='bin/av'
$cp="$base/classes;bin/au/lib/*;bin/at/annotations-26.0.2.jar"
$java="$Jdk/bin/java.exe"
Get-Content "$base/long.csv" -First 1 | Set-Content -Encoding ascii "$base/controls.csv"
foreach ($fork in 1,2,3) {
    $arms=if($fork -eq 2){'original','refresh'}else{'refresh','original'}
    foreach ($case in '4 pooled shared 32','4 pooled fresh 32','4 pooled local 32','1 unpooled shared 32','4 unpooled shared 1') {
        $params=$case.Split(' ')
        foreach ($arm in $arms) {
            $line=& $java -Xms512m -Xmx512m '-Dio.netty.leakDetection.level=advanced' '-Dio.netty.leakDetection.samplingInterval=128' '-Dio.netty.leakDetection.targetRecords=4' -cp "$base/$arm;$cp" lab.Replies @params 65536 $fork $arm
            if ($LASTEXITCODE) {throw $arm}
            $line | Add-Content -Encoding ascii "$base/controls.csv"
            $line
        }
    }
}
