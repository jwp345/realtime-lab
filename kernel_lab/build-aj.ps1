# Use the AI D2 worker separation without enabling the server timeline.
param([string]$Javac='javac',[string]$Go='go')
$ErrorActionPreference='Stop'
New-Item -ItemType Directory -Force bin/aj | Out-Null
$src=Get-Content -Raw bin/ai/Pressure.java
$src=$src.Replace('ctx.writeAndFlush(msg);','AJ.enter(); ctx.writeAndFlush(msg); AJ.leave();')
$src=$src.Replace('ctx.fireChannelInactive();','AJ.save(); ctx.fireChannelInactive();')
$src=$src.Replace('String text = statsText','AJ.tick(ticks); String text = statsText').Replace('log(text);','log(text); AJ.tock(ticks);')
$src=$src.Replace('log("READY");','AJ.init(); log("READY");')
$src | Set-Content -Encoding utf8NoBOM bin/aj/Pressure.java
& $Javac --release 21 -cp 'server/build/install/server/lib/*' -d bin/aj bin/replay/Timeline.java bin/aj/Pressure.java kernel_lab/AJ.java
if ($LASTEXITCODE) { throw 'javac' }
$rtt=Get-Content -Raw bin/replay/rtt.go
$rtt=$rtt.Replace('start, end, rtt int64','start, end, rtt, written int64').Replace('var buf [1]byte','written := time.Now(); var buf [1]byte')
$rtt=$rtt.Replace('int64(elapsed)}','int64(elapsed), written.UnixNano()}').Replace('s.end, s.rtt)','s.end, s.rtt, s.written)')
$rtt | Set-Content -Encoding utf8NoBOM bin/aj/rtt.go
$oldOS,$oldArch,$oldCgo=$env:GOOS,$env:GOARCH,$env:CGO_ENABLED
try {
    $env:GOOS='linux'
    $env:GOARCH='amd64'
    $env:CGO_ENABLED='0'
    Copy-Item bin/replay/main.go bin/aj/main.go
    & $Go build -o bin/aj/rtt bin/aj/main.go bin/aj/rtt.go
    if ($LASTEXITCODE) { throw 'go build' }
    $rtt.Replace('i < 300','i < 100') | Set-Content -Encoding utf8NoBOM bin/aj/short.go
    & $Go build -o bin/aj/short bin/aj/main.go bin/aj/short.go
    if ($LASTEXITCODE) { throw 'go build short' }
} finally {
    $env:GOOS,$env:GOARCH,$env:CGO_ENABLED=$oldOS,$oldArch,$oldCgo
}
