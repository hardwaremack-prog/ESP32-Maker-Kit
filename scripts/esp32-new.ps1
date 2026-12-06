<#
  esp32-new -Name <ProjectName> [-Board heltec-v3|...] [-Type arduino|platformio] [-Where <parent folder>]
  Starts a new project folder with a working starter sketch, README and .gitignore.
#>
param(
  [Parameter(Mandatory=$true)][string]$Name,
  [string]$Board = 'heltec-v3',
  [ValidateSet('arduino','platformio')][string]$Type = 'arduino',
  [string]$Where = (Join-Path $env:USERPROFILE 'ESP32-Projects')
)
. (Join-Path $PSScriptRoot 'boards.ps1')
$b = Resolve-KitBoard $Board
$safe = ($Name -replace '[^A-Za-z0-9_-]', '-')
$dir = Join-Path $Where $safe
if (Test-Path $dir) { Write-Host "$dir already exists - pick another name." -ForegroundColor Red; exit 1 }
New-Item -ItemType Directory -Force -Path $dir | Out-Null

$sketch = @'
// Starter sketch from ESP32 Maker Kit
// Blinks the onboard LED and prints to Serial at 115200.
#ifndef LED_BUILTIN
#define LED_BUILTIN 35   // Heltec V3/V4 white LED
#endif

void setup() {
  Serial.begin(115200);
  pinMode(LED_BUILTIN, OUTPUT);
  Serial.println("Hello from __NAME__!");
}

void loop() {
  digitalWrite(LED_BUILTIN, HIGH);
  delay(500);
  digitalWrite(LED_BUILTIN, LOW);
  delay(500);
}
'@
$sketch = $sketch -replace '__NAME__', $safe

if ($Type -eq 'arduino') {
  Set-Content -Path (Join-Path $dir "$safe.ino") -Value $sketch -Encoding UTF8
} else {
  New-Item -ItemType Directory -Force -Path (Join-Path $dir 'src') | Out-Null
  Set-Content -Path (Join-Path $dir 'src\main.cpp') -Value ("#include <Arduino.h>`r`n" + $sketch) -Encoding UTF8
  $pio = if ($b.Pio) { $b.Pio } else { 'esp32dev' }
  @"
[env:$pio]
platform = espressif32
board = $pio
framework = arduino
monitor_speed = 115200
"@ | Set-Content -Path (Join-Path $dir 'platformio.ini') -Encoding UTF8
}

@"
build/
.pio/
.vscode/
*.bin.tmp
"@ | Set-Content -Path (Join-Path $dir '.gitignore') -Encoding UTF8

@"
# $safe

ESP32 project for **$($b.Note)**.

## Build
``````
esp32-build -Path . -Board $Board
``````

## Flash
``````
esp32-flash -Path . -Board $Board
``````

Made with [ESP32 Maker Kit](https://github.com/hardwaremack-prog/ESP32-Maker-Kit).
"@ | Set-Content -Path (Join-Path $dir 'README.md') -Encoding UTF8

Write-Host "Created $dir" -ForegroundColor Green
Write-Output $dir
