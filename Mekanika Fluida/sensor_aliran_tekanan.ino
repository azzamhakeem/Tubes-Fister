/*
 * Referensi Firmware Arduino Uno/Nano (ATmega328P)
 * Proyek FISTER: Pengukuran Debit (YF-S201) & Tekanan (A0, A1)
 */
#include <Arduino.h>

const uint8_t PIN_FLOW = 2;
const uint8_t PIN_P1   = A0;
const uint8_t PIN_P2   = A1;

const float FLOW_K = 7.5;
const float V_REF = 5.0, ADC_MAX = 1023.0;
const float V_MIN = 0.50, V_MAX = 4.50, P_MAX_KPA = 1200.0;
const float DIAMETER_MM = 12.70;

volatile uint32_t pulseCount = 0;
unsigned long lastTime = 0;

void ISR_flow() { pulseCount++; }

float readVoltageAvg(uint8_t pin, uint8_t n) {
  uint32_t s = 0;
  for (uint8_t i = 0; i < n; i++) { s += analogRead(pin); delayMicroseconds(250); }
  return ((float)s / n) * (V_REF / ADC_MAX);
}

float toKPa(float v) {
  float p = ((v - V_MIN) / (V_MAX - V_MIN)) * P_MAX_KPA;
  return (p < 0.0) ? 0.0 : p;
}

void setup() {
  Serial.begin(9600);
  pinMode(PIN_FLOW, INPUT_PULLUP);
  attachInterrupt(digitalPinToInterrupt(PIN_FLOW), ISR_flow, RISING);
  Serial.println(F("waktu_s,diameter_mm,pulsa,frekuensi_Hz,debit_Lpm,debit_m3s,tekanan1_kPa,tekanan2_kPa,deltaP_kPa"));
  lastTime = millis();
}

void loop() {
  unsigned long now = millis();
  if (now - lastTime >= 1000) {
    noInterrupts(); uint32_t p = pulseCount; pulseCount = 0; interrupts();
    float dt = (now - lastTime) / 1000.0;
    lastTime = now;
    float f = p / dt;
    float qLpm = f / FLOW_K;
    float qM3s = qLpm / 60000.0;
    float p1 = toKPa(readVoltageAvg(PIN_P1, 16));
    float p2 = toKPa(readVoltageAvg(PIN_P2, 16));
    Serial.print(now / 1000.0, 2); Serial.print(',');
    Serial.print(DIAMETER_MM, 2); Serial.print(',');
    Serial.print(p); Serial.print(',');
    Serial.print(f, 2); Serial.print(',');
    Serial.print(qLpm, 3); Serial.print(',');
    Serial.print(qM3s, 6); Serial.print(',');
    Serial.print(p1, 2); Serial.print(',');
    Serial.print(p2, 2); Serial.print(',');
    Serial.println(p1 - p2, 2);
  }
}
