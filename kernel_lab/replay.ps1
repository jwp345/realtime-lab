# Build the historical client and server in the ignored bin directory.
param([string]$Go='go', [string]$Javac='javac')
$ErrorActionPreference = 'Stop'
Push-Location "$PSScriptRoot/.."
$oldOS, $oldArch, $oldCgo = $env:GOOS, $env:GOARCH, $env:CGO_ENABLED
try {
    $env:GOOS = 'linux'
    $env:GOARCH = 'amd64'
    $env:CGO_ENABLED = '0'
    New-Item -ItemType Directory -Force bin/replay | Out-Null
    foreach ($file in 'main.go','rtt.go','Timeline.java','Pressure.java') {
        $dir = if ($file.EndsWith('.go')) {'loadgen/cmd/pressure'} else {'server/src/main/java/lab/server'}
        git show "1dc7dd9:$dir/$file" | Set-Content -Encoding utf8NoBOM "bin/replay/$file"
        if ($LASTEXITCODE) { throw 'git show' }
    }
    & $Javac --release 21 -cp 'server/build/install/server/lib/*' -d bin/replay bin/replay/Timeline.java bin/replay/Pressure.java
    if ($LASTEXITCODE) { throw 'javac' }
    $src = Get-Content -Raw bin/replay/rtt.go
    $reuse = $src.Replace('ping := func()', "var rx, tx [1]byte`n tx[0] = 42`n ping := func()").Replace('c.Write([]byte{42})','c.Write(tx[:])').Replace('var buf [1]byte','buf := &rx').Replace('var samples []time.Duration','samples := make([]time.Duration,0,4096)')
    $reuse | Set-Content -Encoding utf8NoBOM bin/replay/reuse.go
    foreach ($variant in 'rtt','reuse') {
        & $Go build -o "bin/replay/$variant" bin/replay/main.go "bin/replay/$variant.go"
        if ($LASTEXITCODE) { throw 'go build' }
    }
} finally {
    $env:GOOS, $env:GOARCH, $env:CGO_ENABLED = $oldOS, $oldArch, $oldCgo
    Pop-Location
}
