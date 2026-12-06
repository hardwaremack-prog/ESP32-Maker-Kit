// ESP32 Maker Kit example: blink + OLED hello on a Heltec WiFi LoRa 32 V3/V4
// Needs library: "ESP8266 and ESP32 OLED driver for SSD1306 displays"
//   arduino-cli lib install "ESP8266 and ESP32 OLED driver for SSD1306 displays"

#include <Wire.h>
#include <SSD1306Wire.h>

#define LED_PIN   35
#define VEXT_PIN  36   // LOW = power on the OLED
#define OLED_SDA  17
#define OLED_SCL  18
#define OLED_RST  21

SSD1306Wire display(0x3c, OLED_SDA, OLED_SCL);

void setup() {
  Serial.begin(115200);
  pinMode(LED_PIN, OUTPUT);

  pinMode(VEXT_PIN, OUTPUT);
  digitalWrite(VEXT_PIN, LOW);
  delay(50);
  pinMode(OLED_RST, OUTPUT);
  digitalWrite(OLED_RST, LOW);
  delay(20);
  digitalWrite(OLED_RST, HIGH);

  display.init();
  display.flipScreenVertically();
  display.setFont(ArialMT_Plain_16);
  display.drawString(0, 0, "ESP32 Maker Kit");
  display.setFont(ArialMT_Plain_10);
  display.drawString(0, 24, "Built and flashed");
  display.drawString(0, 36, "from the command line!");
  display.display();
  Serial.println("Hello from ESP32 Maker Kit");
}

void loop() {
  static uint32_t n = 0;
  digitalWrite(LED_PIN, n % 2);
  Serial.printf("tick %lu\n", (unsigned long)n++);
  delay(500);
}
