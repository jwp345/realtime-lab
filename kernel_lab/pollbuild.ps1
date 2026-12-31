# Go 1.27.5, Windows host targeting Linux. Leave GOROOT unchanged.
param([string]$Go = 'go')
$ErrorActionPreference = 'Stop'
$oldOS, $oldArch, $oldCgo = $env:GOOS, $env:GOARCH, $env:CGO_ENABLED
Push-Location "$PSScriptRoot/../loadgen"
try {
    $env:GOOS = 'linux'
    $env:GOARCH = 'amd64'
    $env:CGO_ENABLED = '0'
    if ((& $Go env GOVERSION) -ne 'go1.27.5') { throw 'Check runtime ABI' }
    $src = Join-Path (& $Go env GOROOT) 'src/runtime/netpoll_epoll.go'
    $bin = (Resolve-Path ../bin).Path
    $file = Join-Path $bin 'epoll.go'
    $code = [IO.File]::ReadAllText($src)
    $call = 'n, errno := linux.EpollWait(epfd, events[:], int32(len(events)), waitms)'
    $ret = 'return toRun, delta'
    if (!$code.Contains($call) -or !$code.Contains($ret)) { throw 'Unexpected runtime source' }
    $code = $code.Replace($call, "entered := nanotime()`n`t$call`n`tleft := nanotime()")
    $code = $code.Replace($ret, 'if toRun.size == 1 { println("LABPOLL", toRun.head.ptr().goid, entered, left, waitms) }' + "`n`t$ret")
    [IO.File]::WriteAllText($file, $code)
    $overlay = Join-Path $bin 'poll.json'
    [IO.File]::WriteAllText($overlay, (@{Replace=@{$src=$file}} | ConvertTo-Json))
    & $Go build "-overlay=$overlay" -o ../bin/poll ./cmd/pressure
    if ($LASTEXITCODE) { throw 'overlay build failed' }
} finally {
    $env:GOOS, $env:GOARCH, $env:CGO_ENABLED = $oldOS, $oldArch, $oldCgo
    Pop-Location
}
