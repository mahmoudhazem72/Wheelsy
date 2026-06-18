# Wheelsy Project 🦽

Welcome to the Wheelsy project! This repository contains the mobile application workflow, wheelchair hardware guidelines, and the setup instructions for both the **Vision Module** and the **ASR (Automatic Speech Recognition) Module**.



---

## 📱 Mobile Application Workflow

### 🧑‍🦽 Patient Role

1. **Open the App:** Launch the Wheelsy mobile application.
2. **Select Role:** Choose the **Patient** option.
3. **Scan & Register:** Scan the QR code located on the chair and enter your registration information.
4. **Authentication:** You will receive a **Magic Link** via email. Click on it to log in and access the patient home screen.
5. **Preparation:** Turn on **Bluetooth**, wait for the system to prepare, and place your mobile phone securely into the designated placeholder on the chair.
6. **Voice Activation:** Say the wake word **"Wheelsy"** to begin commanding the chair.
7. **Control:** Give directional voice orders such as *Forward*, *Backward*, *Right*, *Left*, or *Stop*. The chair will move accordingly.

### 🧑‍⚕️ Caregiver Role

1. **Open the App:** Launch the Wheelsy mobile application.
2. **Select Role:** Choose the **Caregiver** option.
3. **Register:** Enter your registration information.
4. **Authentication:** You will receive a **Magic Link** via email. Click on it to verify your account.
5. **Connection:** Enter the **OTP code** displayed on or provided by the chair to securely connect to it.
6. **Monitoring:** You can now track the chair’s status, including **Battery level**, **Real-time Location**, and other telemetry data.

---

## 🪑 Wheelchair Hardware Setup

* **Power On:** Turn on the chair using the main power switch.
* ⚠️ **Important Warning:** Ensure that your legs or any obstacles are **not** directly in front of the sensors to avoid interference with calibration, obstacle detection, and movement.

---

## 👁️ Vision Module Setup and Execution

Follow these steps to set up and run the object detection and vision system:

### 1. Clone the Project

```bash
git clone <repository_url>
cd wheelsy-vision

```

### 2. Create and Activate Virtual Environment

```bash
# Create environment
python -m venv venv

# Activate for Windows:
venv\Scripts\activate

# Activate for Linux/macOS:
source venv/bin/activate

```

### 3. Install Required Dependencies

```bash
pip install -r requirements.txt

```

### 4. Model & Script Files

Ensure you have the following files present in the `AI Models/Vision Model/` directory:

* `yolo11n_float16.tflite` (Model weights)
* Python scripts for logic: `Multi-Zone Analysis.py`, `Temporal Consistency.py`, `Float16 export.py`, `Dynamic Confidence Threshold.py`, and `Priority-Based Obstacle Handling.py`.

### 5. Run Object Detection

*(Update the execution command below based on your specific main script from the vision folder)*

```bash
python "Float1 export.py"

```

---

## 🎙️ ASR (Automatic Speech Recognition) Module Setup and Execution

Follow these steps to set up and run the voice command and speech recognition system:

### 1. Clone the Project / Navigate to Directory

```bash
git clone <repository_url>
cd wheelsy-asr

```

### 2. Create and Activate Virtual Environment

```bash
# Create environment
python -m venv venv

# Activate for Windows:
venv\Scripts\activate

# Activate for Linux/macOS:
source venv/bin/activate

```

### 3. Install Required Dependencies

```bash
pip install -r requirements.txt

```

### 4. Model Files

Ensure the following ONNX models and token files are present in your `AI Models/ASR Model/` directory:

* `decoder-epoch-99-avg-1.onnx`
* `joiner-epoch-99-avg-1.onnx`
* `tokens.txt`
* `export-onnx-en-20M.sh` (Shell script for model export if needed)

### 5. Run Speech Recognition

*(Execute your designated voice control script here)*

```bash
python <your_main_asr_script.py>

```

```

```
