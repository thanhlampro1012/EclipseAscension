param(
  [ValidateSet('play','check','bench','low','export')] [string]$Task='play',
  [string]$Godot=$env:GODOT
)
$ErrorActionPreference = 'Stop'
if (-not $Godot) { $Godot = (Get-Command godot -ErrorAction Stop).Source }
$Root = Split-Path $PSScriptRoot -Parent
Push-Location $Root
try {
  $version = & $Godot --version
  if ($version -notmatch '4\.7\.2\.stable') { throw "Use Godot 4.7.2 Standard console. Found $version" }
  switch ($Task) {
    'play' { & $Godot --path $Root }
    'check' {
      $env:GODOT = $Godot
      python tools/check.py
    }
    'bench' { & $Godot --resolution 1920x1080 --script tests/bench.gd }
    'low' { & $Godot --resolution 1280x720 --script tests/bench.gd -- --low }
    'export' {
      $env:GODOT = $Godot
      python tools/check.py
      if ($LASTEXITCODE -ne 0) { throw 'Checks failed' }
      New-Item -Force -ItemType Directory build/windows | Out-Null
      & $Godot --headless --export-release 'Windows Desktop' build/windows/EclipseAscension.exe
      if ($LASTEXITCODE -ne 0) { throw 'Export failed. Check matching templates.' }
      & $Godot --headless --script tools/notices.gd
      if ($LASTEXITCODE -ne 0) { throw "Notices failed" }
      Copy-Item LICENSE,docs/NOTICES.md,game/assets/fonts/OFL-GrenzeGotisch.txt,game/assets/fonts/OFL-AlegreyaSans.txt build/windows/
      # Models and sounds load from this folder next to the EXE.
      Copy-Item custom_assets build/windows/ -Recurse -Force
      Get-ChildItem build/windows -File | Get-FileHash -Algorithm SHA256
    }
  }
  if ($LASTEXITCODE -ne 0) { throw "Task failed ($LASTEXITCODE)" }
} finally { Pop-Location }
