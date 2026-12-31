param([ValidateSet('check','server','loadgen')][string]$Task = 'check')
$ErrorActionPreference = 'Stop'
$jdk = "$HOME\.jdks\corretto-21.0.7"
$go = "$PSScriptRoot\..\..\work\go\bin\go.exe"
$oldJava = $env:JAVA_HOME
Push-Location $PSScriptRoot
try {
    if (Test-Path "$jdk\bin\java.exe") { $env:JAVA_HOME = $jdk }
    if ($Task -ne 'loadgen') {
        $goal = if ($Task -eq 'check') { ':server:build' } else { ':server:run' }
        & .\gradlew.bat $goal
        if ($LASTEXITCODE) { throw 'Gradle failed' }
    }
    if ($Task -ne 'server') {
        if (!(Test-Path $go)) { $go = 'go' }
        Set-Location loadgen
        if ($Task -eq 'check') {
            & $go test ./...
            if ($LASTEXITCODE) { throw 'Go tests failed' }
            & $go build -o ../bin/loadgen.exe .
        } else {
            & $go run .
        }
        if ($LASTEXITCODE) { throw 'Go failed' }
    }
} finally {
    Pop-Location
    $env:JAVA_HOME = $oldJava
}
