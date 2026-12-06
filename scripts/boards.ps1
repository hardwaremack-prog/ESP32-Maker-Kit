# Shared board lookup for the ESP32 Maker Kit.
# Friendly names -> arduino-cli FQBN and PlatformIO board id.

$Global:KitBoards = [ordered]@{
  'heltec-v3' = @{ Fqbn = 'esp32:esp32:heltec_wifi_lora_32_V3'; Pio = 'heltec_wifi_lora_32_V3'; Note = 'Heltec WiFi LoRa 32 V3 (ESP32-S3, SX1262)' }
  'heltec-v4' = @{ Fqbn = 'esp32:esp32:heltec_wifi_lora_32_V4'; Pio = 'heltec_wifi_lora_32_V3'; Note = 'Heltec WiFi LoRa 32 V4 (ESP32-S3). Falls back to V3 settings if your core has no V4 entry.' }
  'nodemcu'   = @{ Fqbn = 'esp32:esp32:esp32';                  Pio = 'esp32dev';               Note = 'Generic ESP32 / NodeMCU-32S dev board' }
  'esp32'     = @{ Fqbn = 'esp32:esp32:esp32';                  Pio = 'esp32dev';               Note = 'Generic ESP32' }
  'esp32-s3'  = @{ Fqbn = 'esp32:esp32:esp32s3';                Pio = 'esp32-s3-devkitc-1';     Note = 'Generic ESP32-S3' }
  'esp32-c3'  = @{ Fqbn = 'esp32:esp32:esp32c3';                Pio = 'esp32-c3-devkitm-1';     Note = 'Generic ESP32-C3' }
}

function Resolve-KitBoard([string]$Board) {
  if (-not $Board) { $Board = 'heltec-v3' }
  $key = $Board.ToLower()
  if ($key -match '^esp32:') { return @{ Fqbn = $Board; Pio = $null; Note = 'custom FQBN' } }
  if (-not $Global:KitBoards.Contains($key)) {
    throw "Unknown board '$Board'. Use one of: $($Global:KitBoards.Keys -join ', ') or a full FQBN like esp32:esp32:esp32s3"
  }
  $b = $Global:KitBoards[$key].Clone()
  if ($key -eq 'heltec-v4' -and (Get-Command arduino-cli -ErrorAction SilentlyContinue)) {
    $all = arduino-cli board listall 2>$null | Out-String
    if ($all -notmatch 'heltec_wifi_lora_32_V4') {
      Write-Host "  (your ESP32 core has no Heltec V4 entry yet - using V3 settings, which run on V4 boards)" -ForegroundColor Yellow
      $b.Fqbn = 'esp32:esp32:heltec_wifi_lora_32_V3'
    }
  }
  return $b
}
