<#
  esp32-build  [-Path <project folder>] [-Board heltec-v3|heltec-v4|nodemcu|esp32-s3|...]
  Compiles a PlatformIO project (has platformio.ini) or an Arduino sketch (.ino).
  Exit code 0 = built clean. Errors are printed so a person or OpenClaw can fix them.
#>
param(
  [string]$Path = '.',
  [string]$Board = 'heltec-v3',
  [string]$Env
)
. (Join-Path $PSScriptRoot 'boards.ps1')
$Path = (Resolve-Path $Path).Path

if (Test-Path (Join-Path $Path 'platformio.ini')) {
  Write-Host "PlatformIO project: $Path" -ForegroundColor Cyan
  $args2 = @('-m','platformio','run','-d',$Path)
  if ($Env) { $args2 += @('-e',$Env) }
  & python @args2
  $code = $LASTEXITCODE
} else {
  $ino = Get-ChildItem -Path $Path -Filter *.ino -File -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $ino) { Write-Host "No platformio.ini or .ino file in $Path" -ForegroundColor Red; exit 2 }
  $b = Resolve-KitBoard $Board
  Write-Host "Arduino sketch: $($ino.Name)  board: $($b.Fqbn)" -ForegroundColor Cyan
  $out = Join-Path $Path 'build'
  arduino-cli compile --fqbn $b.Fqbn --output-dir $out --warnings default $Path
  $code = $LASTEXITCODE
  if ($code -eq 0) { Write-Host "Firmware files are in: $out" }
}

if ($code -eq 0) { Write-Host "BUILD OK" -ForegroundColor Green }
else { Write-Host "BUILD FAILED (exit $code) - read the errors above, fix the code, and run again." -ForegroundColor Red }
exit $code
