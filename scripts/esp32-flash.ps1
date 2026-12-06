<#
  esp32-flash  [-Path <project folder>] [-Board heltec-v3|...] [-Port COMx] [-Monitor]
  Builds and uploads to a plugged-in board. If -Port is left out and exactly one
  board is plugged in, it is used automatically.
#>
param(
  [string]$Path = '.',
  [string]$Board = 'heltec-v3',
  [string]$Port,
  [string]$Env,
  [switch]$Monitor
)
. (Join-Path $PSScriptRoot 'boards.ps1')
$Path = (Resolve-Path $Path).Path

if (-not $Port) {
  $ports = @([System.IO.Ports.SerialPort]::GetPortNames() | Sort-Object -Unique)
  if ($ports.Count -eq 1) { $Port = $ports[0]; Write-Host "Using the only serial port found: $Port" }
  elseif ($ports.Count -eq 0) { Write-Host "No board found. Plug it in with a DATA USB cable (some cables are charge-only)." -ForegroundColor Red; exit 3 }
  else { Write-Host "Several serial ports: $($ports -join ', '). Run again with -Port COMx  (esp32-ports shows which is which)." -ForegroundColor Yellow; exit 4 }
}

if (Test-Path (Join-Path $Path 'platformio.ini')) {
  $a = @('-m','platformio','run','-d',$Path,'-t','upload','--upload-port',$Port)
  if ($Env) { $a += @('-e',$Env) }
  & python @a
  $code = $LASTEXITCODE
  if ($code -eq 0 -and $Monitor) { python -m platformio device monitor -p $Port -b 115200 }
} else {
  $b = Resolve-KitBoard $Board
  arduino-cli compile --fqbn $b.Fqbn $Path
  if ($LASTEXITCODE -ne 0) { Write-Host "Build failed, not uploading." -ForegroundColor Red; exit $LASTEXITCODE }
  arduino-cli upload -p $Port --fqbn $b.Fqbn $Path
  $code = $LASTEXITCODE
  if ($code -eq 0 -and $Monitor) { arduino-cli monitor -p $Port -c baudrate=115200 }
}

if ($code -eq 0) { Write-Host "FLASHED OK on $Port" -ForegroundColor Green }
else { Write-Host "Upload failed. Try holding the BOOT (PRG) button while it connects, or another USB port/cable." -ForegroundColor Red }
exit $code
