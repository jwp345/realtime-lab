param([string]$Jdk=$env:JAVA_HOME)
# Local supplementary controls. Requires the AV refresh build and JCStress jars in bin/ay.
$ErrorActionPreference='Stop'
$cp='bin/au/lib/*;bin/ay/*;bin/at/annotations-26.0.2.jar'
$f='bin/av/refresh/ResourceLeakDetector.java'
if ((git hash-object $f) -ne '6c86936eb27142a8f6d81a495ac86a816cb37044') {throw 'source'}
$src=Get-Content $f -Raw
foreach ($name in 'next','pos') {
    $assignment=if ($name -eq 'pos') {'newHead.pos = prevHead.pos + 1;'} else {'newHead.next = prevHead;'}
    $dir=(New-Item -Type Directory -Force "bin/ay/missing-$name").FullName
    [IO.File]::WriteAllText("$dir/ResourceLeakDetector.java",$src.Replace($assignment,''))
    & "$Jdk/bin/javac.exe" --release 8 -Xlint:-options -proc:none -cp $cp -d $dir "$dir/ResourceLeakDetector.java"
    if ($LASTEXITCODE) {throw 'compile'}
    & "$Jdk/bin/javac.exe" -cp "$dir;$cp" -processor org.openjdk.jcstress.infra.processors.JCStressTestProcessor -d $dir kernel_lab/ay/Races.java
    if ($LASTEXITCODE) {throw 'harness'}
    $lib=(Resolve-Path bin/ay).Path
    $netty=(Resolve-Path bin/au/lib).Path
    Push-Location $dir
    try {
        & "$Jdk/bin/java.exe" -cp "$dir;$lib/*;$netty/*" org.openjdk.jcstress.Main -m quick -af NONE -sc false -f 1 -c 4 -iters 2 -time 100 -jvmArgs '-Xmx256m' -t '.*Retry' -r report -v > log.txt 2>&1
        if (!$LASTEXITCODE -or !(Select-String -Path log.txt -SimpleMatch '1 failed, 0 soft errs, 0 hard errs')) {throw 'mutant survived or harness error'}
        $bad=Select-String -Path log.txt -SimpleMatch 'Forbidden' | Select-Object -First 1
        if (!$bad) {throw 'no forbidden outcome'}
        "$name $($bad.Line.Trim())"
    } finally {Pop-Location}
}
