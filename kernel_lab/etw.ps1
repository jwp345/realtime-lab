# Elevated helper. Fixed kernel provider, no commands read from the control directory.
param([Parameter(Mandatory)][ValidatePattern('^[a-f0-9]{12}$')][string]$Token)
$ErrorActionPreference = 'Stop'
$dir = Join-Path $PSScriptRoot "../bin/af-$Token"
$tool = Join-Path $env:SystemRoot 'System32\logman.exe'
$session = 'NT Kernel Logger'
function Write-LabSignal([string]$Name,[string]$Value) {
    [IO.File]::WriteAllText((Join-Path $dir $Name),$Value)
}
try {
    if (![Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)) { throw 'No admin token' }
    & $tool query $session -ets *> $null
    if (!$LASTEXITCODE) { throw 'Existing kernel session' }
    Write-LabSignal 'ready' 'elevated'
    $clock = [Diagnostics.Stopwatch]::StartNew()
    foreach ($i in 1..8) {
        while (!(Test-Path -LiteralPath "$dir\start$i")) {
            if ($clock.Elapsed.TotalMinutes -ge 12 -or (Test-Path -LiteralPath "$dir\quit")) { return }
            Start-Sleep -Milliseconds 100
        }
        & $tool start $session -p 'Windows Kernel Trace' 0x12 0x5 -bs 128 -nb 32 128 -o "$dir\host$i.etl" -ets *> "$dir\begin$i.log"
        if ($LASTEXITCODE) { throw 'ETW start failed' }
        try {
            Write-LabSignal "active$i" 'yes'
            $until = $clock.Elapsed.TotalSeconds + 14
            while ($clock.Elapsed.TotalSeconds -lt $until -and !(Test-Path -LiteralPath "$dir\stop$i") -and !(Test-Path -LiteralPath "$dir\quit")) {
                Start-Sleep -Milliseconds 50
            }
        } finally {
            & $tool stop $session -ets *> "$dir\end$i.log"
            if ($LASTEXITCODE) { throw 'ETW stop failed' }
            Write-LabSignal "done$i" 'yes'
        }
    }
} catch {
    Write-LabSignal 'error' $_.Exception.Message
    exit 1
}
