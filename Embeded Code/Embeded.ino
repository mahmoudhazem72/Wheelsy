#include <Wire.h>
#include "Adafruit_VL53L0X.h"
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>

// —————————————————————————————————————————
//  تعريف أطراف المواتير
// —————————————————————————————————————————
#define MOTOR_LEFT_PWM  25
#define MOTOR_LEFT_DIR  13
#define MOTOR_RIGHT_PWM 26
#define MOTOR_RIGHT_DIR 32

// —————————————————————————————————————————
// تعريف أطراف الـ I2C المستقلة لكل حساس
// —————————————————————————————————————————
#define I2C_SDA_LEFT 21
#define I2C_SCL_LEFT 22

#define I2C_SDA_RIGHT 33
#define I2C_SCL_RIGHT 27

TwoWire Wire2 = TwoWire(1);

const int freq = 5000;       
const int resolution = 8;    

const int SAFE_DISTANCE = 1000;

const int MOTOR_RIGHT_SPEED = 111; 
const int MOTOR_LEFT_SPEED  = 115; 
const int BACKWARD_RIGHT_SPEED = 108; 
const int BACKWARD_LEFT_SPEED  = 118; 

const int TURN_RIGHT_SPEED = 90; 
const int TURN_LEFT_SPEED  = 90; 

const unsigned long TURN_DURATION_90 = 900; 
unsigned long turnStartTime = 0; 

#define STATUS_LED 2 

// —————————————————————————————————————————
// متغيرات التحكم التدريجي (Ramping)
// —————————————————————————————————————————
int currentLeftSpeed = 0;   
int currentRightSpeed = 0;  
int targetLeftSpeed = 0;    
int targetRightSpeed = 0;   
const int ACCEL_STEP = 30;  

// —————————————————————————————————————————
// تعريف السناسر 
// —————————————————————————————————————————
Adafruit_VL53L0X tofFRight = Adafruit_VL53L0X();
Adafruit_VL53L0X tofFLeft  = Adafruit_VL53L0X();

// —————————————————————————————————————————
// 🆕 متغيرات اكتشاف تجمد السناسر (Freeze Detection)
// —————————————————————————————————————————
uint16_t lastDistRight = 0xFFFF;
uint16_t lastDistLeft  = 0xFFFF;
unsigned long lastChangeTimeRight = 0;
unsigned long lastChangeTimeLeft  = 0;
const unsigned long SENSOR_FREEZE_TIMEOUT = 4000; // 4 ثواني

// —————————————————————————————————————————
// متغيرات حالة الملاحة الذكية
// —————————————————————————————————————————
enum ChairMode { MANUAL, EVADE_TURN, EVADE_FORWARD, EVADE_RETURN_TURN };
ChairMode currentMode = MANUAL;

enum BlockedType { NONE, RIGHT_ONLY, LEFT_ONLY, BOTH };
BlockedType lastBlockType = NONE;

unsigned long actionStartTime = 0;
unsigned long turnBackDuration = 0; 

// —————————————————————————————————————————
// تعريفات البلوتوث
// —————————————————————————————————————————
#define SERVICE_UUID        "0000ffe0-0000-1000-8000-00805f9b34fb"
#define CHARACTERISTIC_UUID "0000ffe1-0000-1000-8000-00805f9b34fb"

BLEServer* pServer = nullptr;
bool deviceConnected = false;
char currentCommand = 'S'; 

// —————————————————————————————————————————
// دالة تهيئة السناسر
// —————————————————————————————————————————
void setupSensors() {
  Wire.begin(I2C_SDA_LEFT, I2C_SCL_LEFT, 100000); 
  Wire2.begin(I2C_SDA_RIGHT, I2C_SCL_RIGHT, 100000); 

  if(!tofFLeft.begin(0x29, false, &Wire)) {
    Serial.println(F("❌ فشل في تهيئة سنسور الـ ToF الشمال!"));
  }
  
  if(!tofFRight.begin(0x29, false, &Wire2)) {
    Serial.println(F("❌ فشل في تهيئة سنسور الـ ToF اليمين!"));
  }

  // تهيئة مؤقتات التجمد
  lastChangeTimeRight = millis();
  lastChangeTimeLeft = millis();
}

// —————————————————————————————————————————
// دوال الموتور الأساسية
// —————————————————————————————————————————
void moveForward()  { targetRightSpeed =  MOTOR_RIGHT_SPEED;    targetLeftSpeed =  MOTOR_LEFT_SPEED; }
void moveBackward() { targetRightSpeed = -BACKWARD_RIGHT_SPEED; targetLeftSpeed = -BACKWARD_LEFT_SPEED; }
void turnLeft()     { targetRightSpeed =  TURN_RIGHT_SPEED;     targetLeftSpeed = -TURN_LEFT_SPEED; }
void turnRight()    { targetRightSpeed = -TURN_RIGHT_SPEED;     targetLeftSpeed =  TURN_LEFT_SPEED; }
void emergencyStop(){ targetRightSpeed = 0; targetLeftSpeed = 0; }

// —————————————————————————————————————————
// updateMotors 
// —————————————————————————————————————————
void updateMotors() {
  // Ramp اليسار
  if (currentLeftSpeed < targetLeftSpeed) {
    currentLeftSpeed += ACCEL_STEP;
    if (currentLeftSpeed > targetLeftSpeed) currentLeftSpeed = targetLeftSpeed;
  } else if (currentLeftSpeed > targetLeftSpeed) {
    currentLeftSpeed -= ACCEL_STEP;
    if (currentLeftSpeed < targetLeftSpeed) currentLeftSpeed = targetLeftSpeed;
  }

  // Ramp اليمين
  if (currentRightSpeed < targetRightSpeed) {
    currentRightSpeed += ACCEL_STEP;
    if (currentRightSpeed > targetRightSpeed) currentRightSpeed = targetRightSpeed;
  } else if (currentRightSpeed > targetRightSpeed) {
    currentRightSpeed -= ACCEL_STEP;
    if (currentRightSpeed < targetRightSpeed) currentRightSpeed = targetRightSpeed;
  }

  // كتابة الموتور الأيسر
  if (currentLeftSpeed >= 0) {
    digitalWrite(MOTOR_LEFT_DIR, HIGH);
    ledcWrite(MOTOR_LEFT_PWM, currentLeftSpeed);
  } else {
    digitalWrite(MOTOR_LEFT_DIR, LOW);
    ledcWrite(MOTOR_LEFT_PWM, -currentLeftSpeed);
  }

  // كتابة الموتور الأيمن
  if (currentRightSpeed >= 0) {
    digitalWrite(MOTOR_RIGHT_DIR, LOW);
    ledcWrite(MOTOR_RIGHT_PWM, currentRightSpeed);
  } else {
    digitalWrite(MOTOR_RIGHT_DIR, HIGH);
    ledcWrite(MOTOR_RIGHT_PWM, -currentRightSpeed);
  }
}

// —————————————————————————————————————————
// BLE Callbacks
// —————————————————————————————————————————
class MyServerCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer* pServer) override { deviceConnected = true; }
  void onDisconnect(BLEServer* pServer) override {
    deviceConnected = false;
    delay(500);
    BLEDevice::getAdvertising()->start();
  }
};

class MyCharCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pCharacteristic) override {
    uint8_t* data = pCharacteristic->getData();
    if (pCharacteristic->getLength() == 0) return;
    char cmd = (char)data[0];

    if (cmd == 'S') {
      currentCommand = 'S';
      currentMode = MANUAL;
      emergencyStop();
    } else if (currentMode == MANUAL) { 
      if (cmd == 'F' || cmd == 'B' || cmd == 'L' || cmd == 'R') {
        currentCommand = cmd;
        if (currentCommand == 'L' || currentCommand == 'R') turnStartTime = millis(); 
      }
    }
  }
};

// —————————————————————————————————————————
// Setup
// —————————————————————————————————————————
void setup() {
  Serial.begin(115200);
  pinMode(MOTOR_LEFT_DIR,  OUTPUT);
  pinMode(MOTOR_RIGHT_DIR, OUTPUT);
  pinMode(STATUS_LED,      OUTPUT);
  
  ledcAttachChannel(MOTOR_LEFT_PWM,  freq, resolution, 0);
  ledcAttachChannel(MOTOR_RIGHT_PWM, freq, resolution, 1);

  emergencyStop();
  updateMotors(); 
  
  setupSensors(); 

  BLEDevice::init("Wheelsy_ESP32");
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());
  BLEService* pService = pServer->createService(SERVICE_UUID);
  BLECharacteristic* pCharacteristic = pService->createCharacteristic(
    CHARACTERISTIC_UUID,
    BLECharacteristic::PROPERTY_WRITE | BLECharacteristic::PROPERTY_WRITE_NR
  );
  pCharacteristic->setCallbacks(new MyCharCallbacks());
  pService->start();
  BLEDevice::getAdvertising()->addServiceUUID(SERVICE_UUID);
  BLEDevice::getAdvertising()->start();
}

// —————————————————————————————————————————
// Loop
// —————————————————————————————————————————
void loop() {
  VL53L0X_RangingMeasurementData_t measFR, measFL;
  tofFRight.rangingTest(&measFR, false); 
  tofFLeft.rangingTest(&measFL, false);

  // —————————————————————————————————————————
  // 🆕 نظام الحماية من تجمد السناسر (Freeze Detection)
  // —————————————————————————————————————————
  
  // 1. فحص السينسور اليمين
  if (measFR.RangeStatus != 4) { // إذا كان يقرأ مسافة فعلية (وليس خارج النطاق)
    if (measFR.RangeMilliMeter == lastDistRight) {
      if (millis() - lastChangeTimeRight > SENSOR_FREEZE_TIMEOUT) {
        Serial.println(F("⚠️ السينسور اليمين معلق! جاري إعادة التهيئة..."));
        tofFRight.begin(0x29, false, &Wire2); // إعادة التهيئة برمجياً
        lastChangeTimeRight = millis();
      }
    } else {
      lastDistRight = measFR.RangeMilliMeter;
      lastChangeTimeRight = millis();
    }
  } else {
    // إذا كان يقرأ "خارج النطاق" باستمرار فهذا طبيعي، نُحدث المؤقت فقط
    lastChangeTimeRight = millis(); 
  }

  // 2. فحص السينسور الشمال
  if (measFL.RangeStatus != 4) { 
    if (measFL.RangeMilliMeter == lastDistLeft) {
      if (millis() - lastChangeTimeLeft > SENSOR_FREEZE_TIMEOUT) {
        Serial.println(F("⚠️ السينسور الشمال معلق! جاري إعادة التهيئة..."));
        tofFLeft.begin(0x29, false, &Wire); // إعادة التهيئة برمجياً
        lastChangeTimeLeft = millis();
      }
    } else {
      lastDistLeft = measFL.RangeMilliMeter;
      lastChangeTimeLeft = millis();
    }
  } else {
    lastChangeTimeLeft = millis();
  }
  // —————————————————————————————————————————

  bool validFR = (measFR.RangeStatus != 4) && (measFR.RangeMilliMeter > 30);
  bool validFL = (measFL.RangeStatus != 4) && (measFL.RangeMilliMeter > 30);

  bool fRightBlocked = validFR && (measFR.RangeMilliMeter < SAFE_DISTANCE);
  bool fLeftBlocked  = validFL && (measFL.RangeMilliMeter < SAFE_DISTANCE);

  // —————————————————————————————————————————
  // State Machine
  // —————————————————————————————————————————
  if (currentMode == MANUAL) {
    if (currentCommand == 'F' && (fRightBlocked || fLeftBlocked)) {
      emergencyStop();
      actionStartTime = millis();

      if (fRightBlocked && fLeftBlocked)  { lastBlockType = BOTH;       currentMode = EVADE_TURN; }
      else if (fRightBlocked)             { lastBlockType = RIGHT_ONLY;  currentMode = EVADE_TURN; }
      else if (fLeftBlocked)              { lastBlockType = LEFT_ONLY;   currentMode = EVADE_TURN; }
    }
  } 
  else if (currentMode == EVADE_TURN) {
    unsigned long elapsed = millis() - actionStartTime;

    if (lastBlockType == RIGHT_ONLY || lastBlockType == BOTH) {
      turnLeft();
      if (!fRightBlocked && !fLeftBlocked) {
        turnBackDuration = elapsed;
        actionStartTime = millis();
        currentMode = EVADE_FORWARD;
      } else if (elapsed >= TURN_DURATION_90) {
        emergencyStop();
        currentCommand = 'S';
        currentMode = MANUAL;
      }
    } else if (lastBlockType == LEFT_ONLY) {
      turnRight();
      if (!fLeftBlocked && !fRightBlocked) {
        turnBackDuration = elapsed;
        actionStartTime = millis();
        currentMode = EVADE_FORWARD;
      } else if (elapsed >= TURN_DURATION_90) {
        emergencyStop();
        currentCommand = 'S';
        currentMode = MANUAL;
      }
    }
  } 
  else if (currentMode == EVADE_FORWARD) {
    moveForward();
    if (millis() - actionStartTime >= 2500) {
      actionStartTime = millis();
      currentMode = EVADE_RETURN_TURN;
    }
    if (fRightBlocked || fLeftBlocked) { currentMode = MANUAL; currentCommand = 'S'; }
  } 
  else if (currentMode == EVADE_RETURN_TURN) {
    if (lastBlockType == RIGHT_ONLY || lastBlockType == BOTH) turnRight();
    else if (lastBlockType == LEFT_ONLY) turnLeft();

    if (millis() - actionStartTime >= turnBackDuration) {
      emergencyStop();
      currentCommand = 'F';
      currentMode = MANUAL;
    }
  }

  // —————————————————————————————————————————
  // الأوامر اليدوية
  // —————————————————————————————————————————
  if (currentMode == MANUAL) {
    switch (currentCommand) {
      case 'F': moveForward();  break;
      case 'B': moveBackward(); break;
      case 'L': { turnLeft();  if (millis() - turnStartTime >= TURN_DURATION_90) currentCommand = 'S'; break; }
      case 'R': { turnRight(); if (millis() - turnStartTime >= TURN_DURATION_90) currentCommand = 'S'; break; }
      case 'S': emergencyStop(); break;
    }
  }

  updateMotors();
  delay(30); 
}