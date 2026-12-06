# esp32-ports : list plugged-in boards / serial ports
if (Get-Command arduino-cli -ErrorAction SilentlyContinue) {
  arduino-cli board list
} else {
  Get-CimInstance Win32_PnPEntity | Where-Object { $_.Name -match '\(COM\d+\)' } | Select-Object -ExpandProperty Name
}
