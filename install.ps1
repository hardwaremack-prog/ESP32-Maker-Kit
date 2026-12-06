<#
  ESP32 Maker Kit installer (Windows 10/11)

  Installs:  Git, GitHub CLI, arduino-cli (+ ESP32 core), Python, PlatformIO (+ espressif32), esptool
  Adds:      esp32-build, esp32-flash, esp32-ports, esp32-new, gh-publish, kit-doctor commands
  Teaches:   OpenClaw the "esp32-maker" skill (if OpenClaw is installed)

  Options:
    -SkipPlatformIO   don't install PlatformIO (saves ~1 GB)
    -SkipArduino      don't install arduino-cli / ESP32 core
    -NoGitHub         skip Git / GitHub CLI and the sign-in step
    -Quiet            don't ask questions (skips GitHub sign-in and git name/email)
#>
param(
  [switch]$SkipPlatformIO,
  [switch]$SkipArduino,
  [switch]$NoGitHub,
  [switch]$Quiet
)

$ErrorActionPreference = 'Continue'
$KitSource = $PSScriptRoot
$KitHome   = Join-Path $env:USERPROFILE 'ESP32-Maker-Kit'
$Esp32Url  = 'https://espressif.github.io/arduino-esp32/package_esp32_index.json'

function Step($n, $msg) { Write-Host ""; Write-Host "[$n] $msg" -ForegroundColor Cyan }
function Ok($msg)       { Write-Host "    OK  $msg" -ForegroundColor Green }
function Warn($msg)     { Write-Host "    !!  $msg" -ForegroundColor Yellow }

function Refresh-Path {
  $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
  $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
  $extra   = @(
    (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links'),
    (Join-Path $env:ProgramFiles 'Git\cmd'),
    (Join-Path $env:ProgramFiles 'GitHub CLI'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312\Scripts'),
    (Join-Path $env:USERPROFILE '.platformio\penv\Scripts')
  ) -join ';'
  $env:Path = "$machine;$user;$extra"
}

function Have($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

function Winget-Install($id, $label) {
  $listed = winget list --id $id -e --accept-source-agreements 2>$null | Out-String
  if ($listed -match [regex]::Escape($id)) { Ok "$label already installed"; return }
  Write-Host "    installing $label ..."
  winget install --id $id -e --silent --accept-source-agreements --accept-package-agreements | Out-Null
  if ($LASTEXITCODE -eq 0) { Ok "$label installed" } else { Warn "$label install returned code $LASTEXITCODE (it may already be installed)" }
}

Write-Host "=============================================================" -ForegroundColor Cyan
Write-Host "  ESP32 Maker Kit  -  build, flash and publish ESP32 projects" -ForegroundColor Cyan
Write-Host "=============================================================" -ForegroundColor Cyan

# ---------------------------------------------------------------- 1. winget
Step 1 'Checking for winget'
if (-not (Have 'winget')) {
  Warn 'winget not found. Install "App Installer" from the Microsoft Store, then run this again.'
  exit 1
}
Ok 'winget found'

# ---------------------------------------------------------------- 2. apps
Step 2 'Installing tools'
if (-not $NoGitHub) {
  Winget-Install 'Git.Git'      'Git'
  Winget-Install 'GitHub.cli'   'GitHub CLI'
}
if (-not $SkipArduino) { Winget-Install 'ArduinoSA.CLI' 'arduino-cli' }
Refresh-Path
if (-not (Have 'python')) { Winget-Install 'Python.Python.3.12' 'Python 3.12'; Refresh-Path }
else { Ok "Python found: $(python --version 2>&1)" }

# ---------------------------------------------------------------- 3. python tools
Step 3 'Installing Python tools (esptool, PlatformIO)'
python -m pip install --upgrade --quiet pip
python -m pip install --upgrade --quiet esptool
if ($LASTEXITCODE -eq 0) { Ok 'esptool' } else { Warn 'esptool install had a problem' }
if (-not $SkipPlatformIO) {
  python -m pip install --upgrade --quiet platformio
  if ($LASTEXITCODE -eq 0) { Ok 'PlatformIO' } else { Warn 'PlatformIO install had a problem' }
}

# ---------------------------------------------------------------- 4. arduino esp32 core
if (-not $SkipArduino -and (Have 'arduino-cli')) {
  Step 4 'Adding ESP32 boards to arduino-cli (Heltec V3/V4, NodeMCU, S3 ...)'
  $cfg = arduino-cli config dump 2>$null | Out-String
  if ($cfg -notmatch 'board_manager') { arduino-cli config init 2>$null | Out-Null }
  $urls = arduino-cli config get board_manager.additional_urls 2>$null | Out-String
  if ($urls -notmatch [regex]::Escape($Esp32Url)) {
    arduino-cli config add board_manager.additional_urls $Esp32Url | Out-Null
  }
  arduino-cli core update-index | Out-Null
  arduino-cli core install esp32:esp32
  if ($LASTEXITCODE -eq 0) { Ok 'esp32 core installed' } else { Warn 'esp32 core install had a problem' }
} elseif (-not $SkipArduino) {
  Step 4 'arduino-cli'
  Warn 'arduino-cli not on PATH yet. Close this window and run install.bat again.'
}

# ---------------------------------------------------------------- 5. platformio esp32
if (-not $SkipPlatformIO) {
  Step 5 'Adding ESP32 platform to PlatformIO (big download, be patient)'
  python -m platformio pkg install --global --platform espressif32
  if ($LASTEXITCODE -eq 0) { Ok 'espressif32 platform installed' } else { Warn 'espressif32 install had a problem' }
}

# ---------------------------------------------------------------- 6. kit commands
Step 6 "Installing kit commands to $KitHome"
New-Item -ItemType Directory -Force -Path $KitHome | Out-Null
foreach ($d in 'scripts','bin','skills','examples') {
  $src = Join-Path $KitSource $d
  if (Test-Path $src) { Copy-Item $src -Destination $KitHome -Recurse -Force }
}
Copy-Item (Join-Path $KitSource 'README.md') $KitHome -Force -ErrorAction SilentlyContinue
$binDir  = Join-Path $KitHome 'bin'
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($userPath -split ';') -notcontains $binDir) {
  [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ';' + $binDir), 'User')
  Ok 'added kit commands to your PATH (open a new window to use them)'
} else { Ok 'kit commands already on PATH' }
$env:Path += ";$binDir"

# ---------------------------------------------------------------- 7. OpenClaw skill
Step 7 'Teaching OpenClaw (esp32-maker skill)'
$ocHome = Join-Path $env:USERPROFILE '.openclaw'
$skillSrc = Join-Path $KitSource 'skills\esp32-maker'
if (Test-Path $ocHome) {
  $targets = @((Join-Path $ocHome 'skills'))
  $ws = Join-Path $ocHome 'workspace'
  if (Test-Path $ws) { $targets += (Join-Path $ws 'skills') }
  foreach ($t in $targets) {
    New-Item -ItemType Directory -Force -Path $t | Out-Null
    Copy-Item $skillSrc -Destination $t -Recurse -Force
    Ok "skill copied to $t\esp32-maker"
  }
  Warn 'Restart OpenClaw (or start a new chat) so it picks up the skill.'
} else {
  Warn "OpenClaw folder not found ($ocHome). Skill is in $KitHome\skills\esp32-maker if you add OpenClaw later."
}

# ---------------------------------------------------------------- 8. git identity + GitHub sign-in
if (-not $NoGitHub -and (Have 'git')) {
  Step 8 'Git and GitHub setup'
  $gname  = git config --global user.name
  $gemail = git config --global user.email
  if (-not $Quiet -and -not $gname)  { $gname  = Read-Host '    Name for your commits (e.g. Charles)';  if ($gname)  { git config --global user.name  $gname } }
  if (-not $Quiet -and -not $gemail) { $gemail = Read-Host '    Email for your commits';                 if ($gemail) { git config --global user.email $gemail } }
  git config --global init.defaultBranch main
  if (Have 'gh') {
    gh auth status 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { Ok 'GitHub CLI already signed in' }
    elseif (-not $Quiet) {
      $ans = Read-Host '    Sign in to GitHub now so the kit (and OpenClaw) can push? [Y/n]'
      if ($ans -notmatch '^[nN]') {
        Write-Host '    A browser will open. YOU do the sign-in - the kit never sees your password.'
        gh auth login --hostname github.com --git-protocol https --web
        gh auth setup-git
      }
    } else { Warn 'Not signed in to GitHub. Run:  gh auth login' }
  } else { Warn 'GitHub CLI not on PATH yet. Open a new window and run:  gh auth login' }
}

# ---------------------------------------------------------------- 9. desktop folder + doctor
Step 9 'Adding the ESP32 Maker Kit folder to your Desktop'
$deskDir = Join-Path ([Environment]::GetFolderPath('Desktop')) 'ESP32 Maker Kit'
New-Item -ItemType Directory -Force -Path $deskDir | Out-Null
Copy-Item (Join-Path $KitSource 'desktop\*') $deskDir -Force -ErrorAction SilentlyContinue
if (Test-Path (Join-Path $deskDir 'READ ME FIRST.txt')) { Ok "Desktop folder ready: $deskDir" } else { Warn 'Could not create the Desktop folder' }
& (Join-Path $KitHome 'scripts\kit-doctor.ps1')

Write-Host ""
Write-Host "All done! Open a NEW terminal window and try:  kit-doctor" -ForegroundColor Green
Write-Host "Or ask OpenClaw: 'make a Heltec V3 sketch that blinks the LED, build it and publish it to GitHub'" -ForegroundColor Green
