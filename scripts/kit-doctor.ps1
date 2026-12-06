# kit-doctor : checks every tool the ESP32 Maker Kit uses
function Check($label, [scriptblock]$cmd) {
  try {
    $v = (& $cmd 2>&1 | Select-Object -First 1) -as [string]
    if ($LASTEXITCODE -ne 0 -or -not $v) { throw 'missing' }
    Write-Host ("  [OK]  {0,-14} {1}" -f $label, $v.Trim()) -ForegroundColor Green
  } catch { Write-Host ("  [--]  {0,-14} not found" -f $label) -ForegroundColor Yellow }
}
Write-Host ""
Write-Host "ESP32 Maker Kit - tool check" -ForegroundColor Cyan
Check 'git'          { git --version }
Check 'gh'           { gh --version }
Check 'arduino-cli'  { arduino-cli version }
Check 'esp32 core'   { arduino-cli core list | Select-String 'esp32:esp32' }
Check 'python'       { python --version }
Check 'esptool'      { python -m esptool version }
Check 'platformio'   { python -m platformio --version }
if (Get-Command gh -ErrorAction SilentlyContinue) {
  $who = gh api user --jq .login 2>$null
  if ($who) { Write-Host ("  [OK]  {0,-14} signed in as {1}" -f 'GitHub', $who) -ForegroundColor Green }
  else      { Write-Host ("  [--]  {0,-14} not signed in (run: gh auth login)" -f 'GitHub') -ForegroundColor Yellow }
}
$skill = Join-Path $env:USERPROFILE '.openclaw\skills\esp32-maker\SKILL.md'
if (Test-Path $skill) { Write-Host ("  [OK]  {0,-14} esp32-maker skill installed" -f 'OpenClaw') -ForegroundColor Green }
else { Write-Host ("  [--]  {0,-14} skill not installed (OpenClaw not found)" -f 'OpenClaw') -ForegroundColor Yellow }
$ports = [System.IO.Ports.SerialPort]::GetPortNames()
Write-Host ("  [..]  {0,-14} {1}" -f 'serial ports', $(if ($ports) { $ports -join ', ' } else { 'none plugged in' }))
Write-Host ""
