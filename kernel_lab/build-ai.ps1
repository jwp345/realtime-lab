# Keep the D2 worker topology even with Timeline disabled.
param([string]$Javac='javac')
$ErrorActionPreference='Stop'
New-Item -ItemType Directory -Force bin/ai | Out-Null
$src=Get-Content -Raw bin/replay/Pressure.java
$guard='var bulk = TRACE != null && '
if (!$src.Contains($guard)) { throw 'Unexpected replay source' }
$src.Replace($guard,'var bulk = ') | Set-Content -Encoding utf8NoBOM bin/ai/Pressure.java
& $Javac --release 21 -cp 'server/build/install/server/lib/*' -d bin/ai bin/replay/Timeline.java bin/ai/Pressure.java
if ($LASTEXITCODE) { throw 'javac' }
