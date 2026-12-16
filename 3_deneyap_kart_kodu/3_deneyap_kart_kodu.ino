// Deneyap Kart Tabanli Topraksiz Tarim Sistemi - Kontrol Kodu
#include <WiFi.h>
#include <WebServer.h>
#include "DHT.h"

#define DHTPIN D0
#define DHTTYPE DHT11
#define LIGHT_PIN A0
#define WATER_PIN A1
#define RELAY_PUMP D1
#define RELAY_LED D2

const char* ssid = "WIFI_ADINIZ";
const char* password = "WIFI_SIFRENIZ";

DHT dht(DHTPIN, DHTTYPE);
WebServer server(80);

bool pumpState = false;
bool ledState = false;
bool autoMode = true;
bool sensorOk = true;

float lastTemp = 23.5;
float lastHum = 58.0;
int lastLight = 65;
int lastWater = 70;

unsigned long lastSensorReadMs = 0;
unsigned long lastWifiCheckMs = 0;
const unsigned long SENSOR_INTERVAL_MS = 2000;
const unsigned long WIFI_RETRY_INTERVAL_MS = 15000;

void applyRelays() {
  // 5V role modulleri genellikle aktif-LOW mantigi ile calisir
  digitalWrite(RELAY_PUMP, pumpState ? LOW : HIGH);
  digitalWrite(RELAY_LED, ledState ? LOW : HIGH);
}

void applyAutoRules() {
  if (!autoMode) return;
  // Isik %35'in altindaysa yetistirme LED'ini ac
  ledState = (lastLight < 35);
  // Su seviyesi %20 uzerindeyse sirkulasyon pompasini calistir
  pumpState = (lastWater > 20);
  applyRelays();
}

void readSensors() {
  float t = dht.readTemperature();
  float h = dht.readHumidity();
  int rawLight = analogRead(LIGHT_PIN);
  int rawWater = analogRead(WATER_PIN);

  if (isnan(t) || isnan(h)) {
    sensorOk = false;
  } else {
    sensorOk = true;
    lastTemp = t;
    lastHum = h;
  }

  lastLight = constrain(map(rawLight, 0, 4095, 0, 100), 0, 100);
  lastWater = constrain(map(rawWater, 0, 4095, 0, 100), 0, 100);

  applyAutoRules();
}

void sendCorsHeaders() {
  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.sendHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
}

void handleOptions() {
  sendCorsHeaders();
  server.send(204, "text/plain", "");
}

String buildStatusJson() {
  String json = "{";
  json += "\"temp\":" + String(lastTemp, 1) + ",";
  json += "\"hum\":" + String(lastHum, 0) + ",";
  json += "\"light\":" + String(lastLight) + ",";
  json += "\"water\":" + String(lastWater) + ",";
  json += "\"pump\":" + String(pumpState ? "true" : "false") + ",";
  json += "\"led\":" + String(ledState ? "true" : "false") + ",";
  json += "\"auto\":" + String(autoMode ? "true" : "false") + ",";
  json += "\"sensorOk\":" + String(sensorOk ? "true" : "false") + ",";
  json += "\"uptime\":" + String(millis() / 1000);
  json += "}";
  return json;
}

void handleData() {
  sendCorsHeaders();
  server.send(200, "application/json", buildStatusJson());
}

void handleControl() {
  if (server.hasArg("auto")) {
    String val = server.arg("auto");
    autoMode = (val == "1" || val == "true");
    if (autoMode) {
      applyAutoRules();
    }
  }

  if (server.hasArg("pump")) {
    autoMode = false;
    String val = server.arg("pump");
    pumpState = (val == "1" || val == "true");
    applyRelays();
  }

  if (server.hasArg("led")) {
    autoMode = false;
    String val = server.arg("led");
    ledState = (val == "1" || val == "true");
    applyRelays();
  }

  sendCorsHeaders();
  server.send(200, "application/json", buildStatusJson());
}

void ensureWifiConnected() {
  if (WiFi.status() == WL_CONNECTED) return;
  unsigned long now = millis();
  if (now - lastWifiCheckMs >= WIFI_RETRY_INTERVAL_MS) {
    lastWifiCheckMs = now;
    WiFi.disconnect();
    WiFi.begin(ssid, password);
  }
}

void setup() {
  Serial.begin(115200);
  pinMode(RELAY_PUMP, OUTPUT);
  pinMode(RELAY_LED, OUTPUT);
  applyRelays();
  dht.begin();

  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  unsigned long startAttempt = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - startAttempt < 15000) {
    delay(300);
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.print("Deneyap Kart IP: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("Wi-Fi baglantisi bekleniyor, loop icinde yeniden denenecek.");
  }

  readSensors();

  server.on("/durum", HTTP_GET, handleData);
  server.on("/durum", HTTP_OPTIONS, handleOptions);
  server.on("/kontrol", HTTP_GET, handleControl);
  server.on("/kontrol", HTTP_POST, handleControl);
  server.on("/kontrol", HTTP_OPTIONS, handleOptions);
  server.begin();
}

void loop() {
  ensureWifiConnected();
  server.handleClient();

  unsigned long now = millis();
  if (now - lastSensorReadMs >= SENSOR_INTERVAL_MS) {
    lastSensorReadMs = now;
    readSensors();
  }
}
