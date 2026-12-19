param(
  [ValidateSet('match','tour','soak')] [string]$Case='match',
  [ValidateSet('normal','low')] [string]$Preset='normal',
  [switch]$SampleSystem,
  [string]$Build=(Join-Path (Split-Path $PSScriptRoot -Parent) 'build/windows'),
  [string]$Output=(Join-Path $env:LOCALAPPDATA ('EclipseAscension/review/' + [guid]::NewGuid().ToString('N')))
)
$ErrorActionPreference = 'Stop'
if ($SampleSystem) { $python = (Get-Command python.exe -ErrorAction Stop).Source }
$exe = Join-Path $Build 'EclipseAscension.exe'
$pack = Join-Path $Build 'EclipseAscension.pck'
$null = New-Item -ItemType Directory -Path $Output
$Output = (Resolve-Path $Output).Path
Get-FileHash -LiteralPath $exe,$pack | Export-Csv "$Output/hashes.csv" -NoTypeInformation -Encoding UTF8
$size = if ($Preset -eq 'low') { '--resolution 1280x720' } else { '--fullscreen --resolution 1920x1080' }
$params = "$size --audio-driver WASAPI --verbose --disable-vsync -- --release-bench $Case $Preset"
$clock = [Diagnostics.Stopwatch]::StartNew()
$p = Start-Process -FilePath $exe -WorkingDirectory $Build -ArgumentList $params -WindowStyle Hidden -PassThru -RedirectStandardOutput "$Output/run.log" -RedirectStandardError "$Output/errors.log"
# Keep the handle alive across Refresh() so Windows PowerShell can read the exit code.
$null = $p.Handle
"PID $($p.Id) $params"
if ($SampleSystem) {
  $argsSystem = "-B `"$PSScriptRoot/sample_release.py`" $($p.Id) `"$Output`""
  $sampler = Start-Process -FilePath $python -ArgumentList $argsSystem -WindowStyle Hidden -PassThru -RedirectStandardOutput "$Output/system.log" -RedirectStandardError "$Output/system.err"
  $null = $sampler.Handle
}
$csv = [IO.StreamWriter]::new("$Output/process.csv")
$gpu = @()
try {
  $csv.WriteLine('ms,working_bytes,peak_bytes,dedicated_bytes,private_bytes')
  while (!$p.WaitForExit(1000)) {
    $p.Refresh()
    if (!$gpu.Count) {
      try {
        $group = [Diagnostics.PerformanceCounterCategory]::new('GPU Process Memory')
        $gpu = @($group.GetInstanceNames() | Where-Object { $_ -like "pid_$($p.Id)_*" } | ForEach-Object {
          [Diagnostics.PerformanceCounter]::new('GPU Process Memory','Dedicated Usage',$_,$true)
        })
      } catch { $gpu = @() }
    }
    $vram = $null
    if ($gpu.Count) {
      try { $vram = ($gpu | ForEach-Object { $_.RawValue } | Measure-Object -Sum).Sum }
      catch { $vram = $null }
    }
    if (!$p.HasExited) {
      $csv.WriteLine("$($clock.ElapsedMilliseconds),$($p.WorkingSet64),$($p.PeakWorkingSet64),$vram,$($p.PrivateMemorySize64)")
      $csv.Flush()
    }
  }
  $p.WaitForExit()
  if ($SampleSystem) { $sampler.WaitForExit() }
} finally {
  $csv.Dispose()
  foreach ($counter in $gpu) { $counter.Dispose() }
}
$log = Get-Content "$Output/run.log" -Encoding UTF8
$log | Select-String 'BENCH |TITLE_US|BENCH_END' | ForEach-Object { $_.Line }
$run = $log | Select-String 'directory=user://(release-[0-9]+-[0-9]+)/' | Select-Object -First 1
if ($run) {
  $folder = Join-Path $env:APPDATA ('Godot/app_userdata/Eclipse Ascension/' + $run.Matches[0].Groups[1].Value)
  Copy-Item -LiteralPath "$folder/frames.csv" -Destination $Output
}
$expected = if ($Preset -eq 'low') { '1280, 720' } else { '1920, 1080' }
"Exit code [$($p.ExitCode)]" | Set-Content "$Output/exit.txt"
if ($p.ExitCode -ne 0 -or !$run -or !($log -match 'BENCH_END ok=true') -or
    !($log -like "*window=($expected) viewport=($expected)*vsync=0*release=true*") -or
    !($log -match 'WASAPI: detected') -or
    (Select-String -Path "$Output/errors.log","$Output/run.log" -Pattern 'ERROR:|instances were leaked|Dummy audio' -Quiet)) {
  throw "Review incomplete or invalid run in $Output"
}
if ($SampleSystem) {
  if ($sampler.ExitCode -ne 0 -or !(Test-Path "$Output/system.csv")) {
    throw "Review sampler errors in $Output/system.err"
  }
}
"Saved $Output"
