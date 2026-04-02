# 🌌 Sensorium AI — Tactical Sensory Intelligence

![Sensorium AI Banner](assets/hero_banner.png)

> **"The ultimate sensory interface for field intelligence and environmental awareness."**

Sensorium AI is a high-performance Flutter-based tactical dashboard designed for real-time environmental monitoring, hardware telemetry, and field intelligence gathering. With a stark, high-contrast tactical UI and deep hardware integration, it provides an unparalleled overview of your surroundings.

---

## ⚡ Core Pillars

### 🛰️ Real-Time Telemetry
Monitor every byte of data your hardware can provide. From high-precision GPS tracking to atmospheric pressure and magnetic field flux.

### 🤖 Intelligence Hub
An integrated communication and AI analysis module designed to process incoming data and provide actionable tactical insights in the field.

### 👻 Ghost Mode
Proprietary background synchronization engine. Keep data logging and telemetry active even when the device is locked or the app is minimized.

---

## 🚀 Key Features

*   **Comprehensive Sensor Suite**: Integration with Accelerometer, Gyroscope, Magnetometer, Compass, Proximity, Pedometer, Light, and Noise sensors.
*   **Hardware Diagnostics**: Real-time monitoring of Battery health, Network connectivity, Disk space, and BLE/USB peripherals.
*   **Tactical Data Viz**: High-definition charts and indicators for rapid data assimilation using `fl_chart`.
*   **Modular Architecture**: Extensible library system allowing for mission-specific modules to be loaded and managed dynamically.
*   **Persistent Logistics**: Local notifications and background services to ensure zero data loss during operations.

---

## 🛠 Tech Stack

*   **Framework**: [Flutter](https://flutter.dev) — Multi-platform performance.
*   **Logic**: [Dart](https://dart.dev) & [Provider](https://pub.dev/packages/provider) — Robust reactive state management.
*   **Aesthetics**: 
    - **Typography**: [Share Tech Mono](https://fonts.google.com/specimen/Share+Tech+Mono) for that tactical, high-tech vibe.
    - **Theme**: High-contrast OLED-optimized Dark Mode (#0A0A0A base).
*   **Visualization**: [FL Chart](https://pub.dev/packages/fl_chart) for complex telemetry rendering.
*   **Peripherals**: Bluetooth Plus, USB Serial, and Background Services for hardware-level control.

---

## 📂 Project Structure

```bash
lib/
├── core/           # 🧠 Services, State, and Global Logic
│   ├── services/   # Hardware, API, & Sensor Services
│   └── utils/      # Tactical formatting and helpers
├── modules/        # 📦 Feature-based modules
│   ├── explore/    # Main Tactical Dashboard
│   ├── chat/       # Intelligence Hub
│   ├── gallery/    # Intelligence Assets
│   └── module/     # Library management
└── shared/         # 🧱 Reusable tactical UI components
```

---

## 🏁 Getting Started

### Prerequisites
*   Flutter SDK (^3.11.1)
*   Android Studio / VS Code with Flutter Extension
*   A physical device (highly recommended for sensor accuracy)

### Quick Launch
1.  **Clone the repository**
    ```bash
    git clone https://github.com/arsofyan7/sensorium.git
    ```
2.  **Install dependencies**
    ```bash
    flutter pub get
    ```
3.  **Run the tactical link**
    ```bash
    flutter run
    ```

---

## 🛡️ Security & Privacy
Sensorium AI is built with privacy in mind. Selective "Ghost Mode" allows for encrypted background logging only when explicitly authorized by the operator.

---
*Developed by **Antigravity** for the Sensorium Project.*
