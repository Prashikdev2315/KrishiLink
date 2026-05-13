<div align="center">

<img src="assets/images/logo.png" alt="Kisan Saathi Logo" width="100" height="100" style="border-radius: 20px;" />

# 🌾 Kisan Saathi

### *Your Smart Field Companion — किसान साथी*

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-RTDB-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey?style=for-the-badge&logo=android)](https://flutter.dev/multi-platform)

> **Kisan Saathi** is an IoT-powered smart agriculture Flutter app designed to help Indian farmers monitor their field health in real time, receive AI-driven fertiliser recommendations, and manage both soil preparation (Phase 1) and flooded-field stages (Phase 2) — all through a beautiful, multilingual mobile interface.

</div>

---

## 📋 Table of Contents

- [✨ Features](#-features)
- [📱 Screens Overview](#-screens-overview)
- [🏗️ Architecture](#️-architecture)
- [🛠️ Tech Stack](#️-tech-stack)
- [📡 Hardware Integration (ESP32)](#-hardware-integration-esp32)
- [🌐 Multilingual Support](#-multilingual-support)
- [🚀 Getting Started](#-getting-started)
- [⚙️ Configuration](#️-configuration)
- [📂 Project Structure](#-project-structure)
- [🔌 API Reference](#-api-reference)
- [🔥 Firebase Setup](#-firebase-setup)
- [🤖 AI Recommendations](#-ai-recommendations)
- [📊 Sensor Parameters](#-sensor-parameters)
- [🛣️ Roadmap](#️-roadmap)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)

---

## ✨ Features

### 🌱 Core Capabilities
| Feature | Description |
|---|---|
| **Live Sensor Monitoring** | Real-time soil data (N, P, K, pH, EC) from ESP32 sensors via Firebase RTDB |
| **Two-Phase Field Analysis** | Phase 1 — Soil Preparation; Phase 2 — Flooded Field (ORP/water depth) |
| **Timed Sensor Buffering** | 90s (Phase 1) / 60s (Phase 2) countdown captures data silently in the background |
| **AI-Powered Advice** | LLM-generated fertiliser recommendations (Urea, DAP, MOP, Lime, Gypsum) per acre |
| **Smart Alerts** | Automatic alerts for critical soil conditions (low N, high pH, oxygen stress, etc.) |
| **Scan History** | Timestamped log of every soil check with readings and recommendations |
| **Contextual Chat** | Per-phase AI chat to ask questions about your field after each analysis |
| **Device Linking** | Link ESP32 sensor via QR code or manual device code |
| **Multilingual UI** | Full support for 8 Indian languages |

### 🎨 UX & Design
- **Material 3** design system with a warm, nature-inspired color palette (`#2D5F4C` forest green + `#B8956A` wheat gold)
- **Animated transitions** — `AnimatedSwitcher`, `AnimatedContainer`, fade+slide page routes
- **Bouncing scroll physics** and haptic feedback throughout
- **Portrait-only** orientation lock for consistent field use
- Fully **responsive** layouts using `ConstrainedBox`, `Wrap`, and flexible widgets

---

## 📱 Screens Overview

```
Splash Screen
    └── Login Screen
            └── Sign Up Screen
            └── Machine Linking Screen (Device Pairing)
                    └── Main Navigation Screen (Indexed Stack)
                            ├── 🏠 Home — Your Field (Phase 1 / Phase 2 control)
                            ├── 🌿 Field Health (live sensor card view)
                            ├── 💡 Advice (AI fertiliser recommendations)
                            ├── 🔔 Alerts (automated field warnings)
                            ├── 📋 History (past scan records)
                            └── 👤 Profile (language settings, logout)
```

| Screen | Key Function |
|---|---|
| **Your Field** | Phase selector, ON/OFF countdown toggle, reading tiles, contextual chat |
| **Field Health** | Color-coded sensor cards (N, P, K, pH, EC, Water Depth) with progress bars |
| **Advice** | Fertiliser dosage cards + LLM recommendation banner + ORP flood-water guidance |
| **Alerts** | Auto-generated alerts from soil state; badge count on nav bar |
| **History** | Timestamped list of all analyses with status labels and expandable readings |
| **Profile** | Mobile number display, language switcher, logout |

---

## 🏗️ Architecture

Kisan Saathi follows a clean, **Provider-based state management** architecture with a sealed `ApiResult` type for safe, exception-free API communication.

```
┌─────────────────────────────────────────────────────────┐
│                        UI Layer                         │
│  Screens  ──→  Provider.watch<State>() / context.read  │
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────┐
│                    State Layer                          │
│  SoilHealthState  │  AlertState  │  HistoryState        │
│  LanguageProvider                                       │
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────┐
│                 Repository / Service Layer              │
│  SensorRepository (Dio)  │  ApiService (http)          │
│  fetchFromFirebase()     │  phase1Start(), phase2Start()│
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────┐
│                  Data / Backend                         │
│  Firebase RTDB (live sensor feed)                       │
│  Custom Python API Server (LLM recommendations)         │
│  ESP32 Hardware Sensor                                  │
└─────────────────────────────────────────────────────────┘
```

### State Management (Provider)

| Provider | Responsibility |
|---|---|
| `SoilHealthState` | Central truth for both phases — sensor readings, LLM advice, chat history, loading/error state |
| `AlertState` | Derives alerts from `SoilHealthState`; tracks read/unread counts |
| `HistoryState` | Appends a record after every successful phase analysis |
| `LanguageProvider` | Persists and switches the selected language via `SharedPreferences` |

### ApiResult Pattern
```dart
// No raw exceptions ever cross the repository boundary
abstract class ApiResult<T> { }
class ApiSuccess<T> extends ApiResult<T> { final T data; }
class ApiError<T>   extends ApiResult<T> { final String message; }
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter 3.x (Dart 3.x) |
| **State Management** | `provider ^6.1.1` |
| **HTTP Client** | `dio ^5.7.0` (SensorRepository) + `http ^1.2.2` (ApiService) |
| **Local Storage** | `shared_preferences ^2.2.2` |
| **Backend Database** | Firebase Realtime Database (REST) |
| **AI/LLM** | Groq Cloud — `llama-3.1-8b-instant` (via custom Python API) |
| **Hardware** | ESP32 microcontroller + NPK / pH / EC / ORP sensors |
| **Design System** | Material 3, Inter font, custom color scheme |
| **Minimum SDK** | Dart `>=2.17.0 <4.0.0` |

---

## 📡 Hardware Integration (ESP32)

The app is designed to work with an **ESP32-based field sensor** that measures:

| Sensor | Parameter | Unit | Phase |
|---|---|---|---|
| NPK Sensor | Nitrogen (N) | ppm | Phase 1 |
| NPK Sensor | Phosphorus (P) | ppm | Phase 1 |
| NPK Sensor | Potassium (K) | ppm | Phase 1 |
| pH Sensor | Soil pH | — | Phase 1 |
| EC Sensor | Electrical Conductivity | dS/m (or µS/cm) | Phase 1 |
| ORP Sensor | Oxidation-Reduction Potential | mV (proxy for water depth) | Phase 2 |

### Data Flow
1. **ESP32** reads sensor values and pushes them to **Firebase RTDB** (`/sensor` node)
2. App polls Firebase every **5 seconds** during the countdown window (`SensorRepository.fetchFromFirebase`)
3. After the countdown, the app calls the **Python API server** with the buffered reading
4. The API returns fertiliser dosages + an LLM recommendation text
5. Results are committed to `SoilHealthState` and displayed across all screens

### Flexible Payload Normalization
`SensorRepository` accepts multiple payload shapes (nested `esp_sample`, flat root, `npk` sub-map, etc.) so the app is robust to firmware variations:
```dart
'ec': ecDs ?? (ecUS != null ? ecUS / 1000.0 : null)
// Handles both dS/m and µS/cm from firmware
```

---

## 🌐 Multilingual Support

The app ships with **8 fully translated languages** — every UI string is translated:

| Language | Script | Code |
|---|---|---|
| English | Latin | `English` |
| Hindi | Devanagari | `Hindi` |
| Bengali | Bengali | `Bengali` |
| Marathi | Devanagari | `Marathi` |
| Telugu | Telugu | `Telugu` |
| Tamil | Tamil | `Tamil` |
| Gujarati | Gujarati | `Gujarati` |
| Urdu | Arabic | `Urdu` |
| Kannada | Kannada | `Kannada` |

- Language is chosen at **sign-up** and persisted with `SharedPreferences`
- Can be changed at any time from the **Profile** screen
- All screens use `lang.t('key')` / `TranslatedText` widget for instant switching

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) **≥ 3.0**
- Android Studio / VS Code with Flutter & Dart plugins
- An Android device or emulator (API 21+)
- (Optional) iOS device / Simulator with Xcode

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/YOUR_USERNAME/kisan_saathi.git
cd kisan_saathi

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

> **Note:** Without a live ESP32 sensor, the app will display an "offline" state. You can configure mock data via `ApiService.getMockData()` for UI testing.

### Build (Release APK)
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## ⚙️ Configuration

### API Server URL
Update the base URL in both service files to point to your Python server:

**`lib/sensor_repository.dart`**
```dart
static const String _baseUrl = 'http://<YOUR_SERVER_IP>:8000';
```

**`lib/api_service.dart`**
```dart
static const String baseUrl = 'http://<YOUR_SERVER_IP>:8000';
```

### Firebase RTDB URL
Update the Firebase database URL and node path in `lib/sensor_repository.dart`:
```dart
static const String firebaseDatabaseUrl =
    'https://<YOUR-PROJECT>-default-rtdb.firebaseio.com';

static const String firebaseDefaultNodePath = 'sensor';
// Change 'sensor' to the RTDB node where your ESP32 pushes data
```

### LLM Model
The AI model name is passed per-request and defaults to `llama-3.1-8b-instant`. To change it:
```dart
// lib/api_service.dart
String modelName = 'llama-3.1-8b-instant', // change here
```

---

## 📂 Project Structure

```
kisan_saathi/
├── lib/
│   ├── main.dart                    # App entry point, Provider setup, theme
│   ├── app_translations.dart        # All UI strings for 9 languages
│   ├── language_provider.dart       # Language state + persistence
│   ├── translated_text.dart         # Convenience widget for localized text
│   │
│   ├── splash_screen.dart           # Animated splash with auto-navigate
│   ├── login_screen.dart            # Mobile number login
│   ├── signup_screen.dart           # New account registration
│   ├── machine_linking_screen.dart  # QR / manual device pairing
│   ├── main_navigation_screen.dart  # IndexedStack bottom-nav controller
│   │
│   ├── your_field_screen.dart       # Home: countdown, ON/OFF, chat
│   ├── field_health_screen.dart     # Live sensor cards (Phase 1 / Phase 2)
│   ├── advice_screen.dart           # AI fertiliser recommendations
│   ├── alerts_screen.dart           # Automated field alerts
│   ├── history_screen.dart          # Past soil check records
│   ├── profile_screen.dart          # User profile, language settings
│   │
│   ├── sensor_repository.dart       # Firebase + API data layer (ApiResult)
│   ├── api_service.dart             # HTTP service for Python backend
│   ├── api_debug_service.dart       # Debug utilities
│   ├── api_debug_page.dart          # Developer debug screen
│   │
│   ├── soil_health_state.dart       # Central state: readings, advice, chat
│   ├── soil_health_model.dart       # Data model: SoilHealthModel
│   ├── sensor_reading.dart          # Raw sensor data model
│   ├── alert_state.dart             # Alert generation & tracking
│   ├── history_state.dart           # Scan history management
│   └── voice_recording_service.dart # (WIP) Voice query support
│
├── assets/
│   └── images/
│       └── logo.png                 # App logo
│
├── android/                         # Android-specific configs
├── ios/                             # iOS-specific configs
├── pubspec.yaml                     # Dependencies & assets
└── README.md
```

---

## 🔌 API Reference

The app communicates with a custom **Python REST API server** (FastAPI/Flask) running on your local network or cloud. Below are the endpoints used:

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/health` | Server health check |
| `GET` | `/api/esp/sample` | Fetch demo sensor data |
| `GET` | `/api/esp/latest` | Latest ESP32 reading |
| `GET` | `/api/esp/history?limit=N` | Sensor reading history |
| `POST` | `/api/esp/ingest` | Ingest raw sensor payload |
| `POST` | `/api/esp/phase1` | Submit Phase 1 data |
| `POST` | `/api/esp/phase2` | Submit Phase 2 ORP data |
| `POST` | `/api/phase1/start` | Start Phase 1 analysis + LLM |
| `POST` | `/api/phase2/start` | Start Phase 2 analysis + LLM |
| `GET` | `/api/chat/history/{id}` | Fetch chat history for session |
| `POST` | `/api/chat/followup` | Send follow-up chat question |
| `GET` | `/api/alerts` | Fetch server-side alerts |
| `GET` | `/api/test/demo` | Full demo JSON for testing |

### Phase 1 Request Body
```json
{
  "N": 78.0,
  "P": 45.0,
  "K": 60.0,
  "ph": 6.5,
  "EC_uS_cm": 850.0,
  "model_name": "llama-3.1-8b-instant",
  "device_id": "ESP32-001",
  "timestamp": "2026-05-13T07:00:00Z"
}
```

### Phase 2 Request Body
```json
{
  "ORP_mV": 120.0,
  "model_name": "llama-3.1-8b-instant",
  "device_id": "ESP32-001",
  "timestamp": "2026-05-13T07:00:00Z"
}
```

---

## 🔥 Firebase Setup

1. Create a **Firebase project** at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Realtime Database** and set rules to allow read:
   ```json
   {
     "rules": {
       ".read": true,
       ".write": false
     }
   }
   ```
3. Your ESP32 firmware should push data to the `/sensor` node in this format:
   ```json
   {
     "sensor": {
       "npk": { "n": 78, "p": 45, "k": 60 },
       "ec": { "ec": 0.85 },
       "ph": 6.5,
       "orp": 120.0,
       "timestamp": "2026-05-13T07:00:00Z"
     }
   }
   ```
4. Update `firebaseDatabaseUrl` and `firebaseDefaultNodePath` in `sensor_repository.dart`
5. *(Optional)* Add `google-services.json` (Android) / `GoogleService-Info.plist` (iOS) if using Firebase Auth or Firestore in future

> **Note:** The current implementation uses Firebase RTDB via its **REST API** (no FlutterFire SDK required), which means no `google-services.json` is needed for basic sensor polling.

---

## 🤖 AI Recommendations

Kisan Saathi uses a **LLM (Large Language Model)** — `llama-3.1-8b-instant` via Groq API — to generate agronomic advice based on real sensor readings.

### Phase 1 — Soil Preparation Output
After analysis, the server returns:

| Field | Description |
|---|---|
| `urea_kg_per_acre` | Recommended Urea dosage |
| `dap_kg_per_acre` | Recommended DAP (Di-Ammonium Phosphate) |
| `mop_kg_per_acre` | Recommended MOP (Muriate of Potash) |
| `lime_kg_per_acre` | Lime application for pH correction |
| `gypsum_kg_per_acre` | Gypsum for EC management |
| `low_ec_boost_kg` | Extra fertiliser boost for low-EC soil |
| `water_required_liters` | Estimated water need |
| `llm_recommendation` | Free-text AI advice paragraph |

### Phase 2 — Flooded Field Output
| Field | Description |
|---|---|
| `orp_flood_water_liters` | Signed value: +ve = add water, -ve = drain water |
| `llm_recommendation` | Free-text flooding advice |

---

## 📊 Sensor Parameters

### Phase 1 — Soil Health Thresholds

| Parameter | Optimal Range | Status Labels |
|---|---|---|
| Nitrogen (N) | 70–120 ppm | Optimal / Low / High |
| Phosphorus (P) | 30–60 ppm | Optimal / Low / High |
| Potassium (K) | 40–80 ppm | Optimal / Low / High |
| Soil pH | 6.0–7.0 | Optimal / Too Acidic / Alkaline |
| EC | 0.5–1.5 dS/m | Optimal / Low / High |

### Phase 2 — Flooded Field
| Parameter | Optimal Range | Notes |
|---|---|---|
| ORP / Water Depth | 5–15 cm equivalent | Measured via ORP sensor as proxy |

### Status Color Coding
| Color | Meaning |
|---|---|
| 🟢 Green | Optimal — no action needed |
| 🟡 Yellow | Warning — monitor closely |
| 🔴 Red | Critical — immediate action required |

---

## 🛣️ Roadmap

- [x] Phase 1: Soil preparation analysis (N, P, K, pH, EC)
- [x] Phase 2: Flooded field ORP monitoring
- [x] Firebase RTDB live sensor polling
- [x] AI fertiliser recommendations (LLM)
- [x] Contextual in-app chat
- [x] Multilingual support (9 languages)
- [x] Alerts system with badge count
- [x] Scan history with per-entry details
- [x] Device linking (manual code + QR stub)
- [ ] QR code scanner (hardware camera integration)
- [ ] Push notifications for critical alerts
- [ ] Voice query support (VoiceRecordingService — WIP)
- [ ] Offline mode with local caching
- [ ] Multi-field / farm management
- [ ] Weather API integration
- [ ] Crop calendar & seasonal planting tips

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. **Fork** the repository
2. Create a feature branch: `git checkout -b feature/your-feature-name`
3. Make your changes and **test** them on a physical device if possible
4. Ensure the app builds without errors: `flutter build apk`
5. Commit with a clear message: `git commit -m "feat: add voice query support"`
6. **Push** to your fork: `git push origin feature/your-feature-name`
7. Open a **Pull Request** describing your changes

### Code Style
- Follow the existing `dart format`-compliant style
- Use `const` constructors wherever possible
- Avoid re-adding hardcoded strings — use `lang.t('key')` and add keys to `app_translations.dart`
- State mutations must go through `ChangeNotifier` providers, not directly in UI widgets

---

## 📄 License

```
MIT License

Copyright (c) 2026 Kisan Saathi Contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
```

---

<div align="center">

**Made with ❤️ for Indian Farmers**

*किसान साथी — हर खेत की देखभाल*

</div>
