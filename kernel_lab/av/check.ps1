param([string]$Jdk=$env:JAVA_HOME,[ValidateSet('guard','refresh')][string]$Arm='guard')
$ErrorActionPreference='Stop'
$dir=(New-Item -ItemType Directory -Force bin/av/check).FullName
$cp="bin/av/$Arm;$dir;bin/au/lib/*;bin/at/*"
$checks=Get-Content kernel_lab/at/Checks.java -Raw
# Detect the non-final shape, but require the original callback behavior.
$checks=$checks.Replace('ARM.equals("original")','ARM.equals("reuse")')
[IO.File]::WriteAllText("$dir/Checks.java",$checks)
& "$Jdk/bin/javac.exe" -proc:none -cp $cp -d $dir "$dir/Checks.java"
if ($LASTEXITCODE) {throw 'compile'}
foreach ($mode in '4:true','4:false','1024:true','0:true') {
    $target,$close=$mode.Split(':')
    & "$Jdk/bin/java.exe" -ea -Xmx512m "-Dio.netty.leakDetection.targetRecords=$target" "-Dio.netty.leakDetection.trackClose=$close" -cp $cp lab.Checks reuse
    if ($LASTEXITCODE) {throw $mode}
}
# Also stress the actual optimized path, without a hint on any writer.
$checks=$checks.Replace('t.record(prefix+j);','t.record();').Replace('s!=null && s.startsWith("W")','s==null').Replace('if(verifyNames) check(seen.add(s),"duplicate");','')
[IO.File]::WriteAllText("$dir/Checks.java",$checks)
& "$Jdk/bin/javac.exe" -proc:none -cp $cp -d $dir "$dir/Checks.java"
if ($LASTEXITCODE) {throw 'compile'}
'No-hint writers'
foreach ($target in 4,1024) {
    & "$Jdk/bin/java.exe" -ea -Xmx512m "-Dio.netty.leakDetection.targetRecords=$target" -cp $cp lab.Checks reuse
    if ($LASTEXITCODE) {throw $target}
}
