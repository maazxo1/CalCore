<div align="center">

# CalCore

### AI-Powered Nutrition Analysis

*Snap a photo of your meal — get precise calories and macros in seconds.*

[![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-red)](#license)

</div>

---

## Overview

CalCore is a Flutter mobile app that analyses meals through photos using a local AI pipeline. Point your camera at any plate of food and the app returns a full nutritional breakdown — calories, protein, carbs, fat and fibre — per detected food item. Results are logged to a persistent history with streak tracking, weekly charts, and a built-in TDEE calculator for personalised daily goals.

> **Note:** CalCore requires the [CalCore Pipeline](#ai-pipeline) Python server to be running and reachable on your local network. The app is a frontend — all AI processing happens on the server.

---

## Screenshots

<div align="center">
<table>
  <tr>
    <td align="center"><img src="screenshots/1.jpeg" width="260"/></td>
    <td align="center"><img src="screenshots/2.jpeg" width="260"/></td>
    <td align="center"><img src="screenshots/3.jpeg" width="260"/></td>
  </tr>
  <tr>
    <td align="center">Home &amp; Analysis</td>
    <td align="center">Meal Results &amp; Logging</td>
    <td align="center">Stats &amp; History</td>
  </tr>
</table>
</div>

---

## Features

| Feature | Description |
|---|---|
| **AI Food Detection** | Detects and identifies multiple food items in a single photo |
| **Multi-Angle Analysis** | Upload up to 3 photos of the same meal for better accuracy |
| **Full Macro Breakdown** | Calories, protein, carbs, fat and fibre per item and per meal |
| **Meal Logging** | Save any analysis result to your history with one tap |
| **Daily Progress Banner** | Live calorie & macro progress bar on the home screen |
| **Meal History** | Browse all logged meals grouped by day |
| **Weekly Stats** | 7-day calorie bar chart, macro breakdown, streak counter, best day card |
| **TDEE Calculator** | Mifflin-St Jeor BMR → TDEE with one-tap goal presets (lose / maintain / gain) |
| **Onboarding** | First-launch flow: server setup → goal configuration → get started |
| **Hamburger Drawer** | Full navigation to all screens with live today's progress in the header |
| **Streak Tracking** | Consecutive days with logged meals, displayed on home and in the drawer |
| **Server Health Indicator** | Live online/offline pill in the app bar |

---

## Prerequisites

Before running the app, make sure you have the following:

| Requirement | Version | Notes |
|---|---|---|
| [Flutter SDK](https://docs.flutter.dev/get-started/install) | ≥ 3.10 | Includes Dart SDK |
| Dart | ≥ 3.0 | Bundled with Flutter |
| CalCore Pipeline server | latest | Must be running and reachable on your network |
| Android device / emulator | Android 6.0+ | Or run on Windows / Chrome |

---

## Getting Started

### Step 1 — Set up the AI Pipeline server

CalCore cannot analyse food without the Python backend. Set it up first:

👉 **[CalCore-Pipeline — GitHub](https://github.com/maazxo1/CalCore-Pipeline)**

Follow the instructions in that repository to install dependencies, download model weights, and start the server. Once running, the server will be available at an address like `http://192.168.x.x:8000`. Note this address — you will need it in Step 4.

---

### Step 2 — Clone this repository

```bash
git clone https://github.com/maazxo1/calcore.git
cd calcore
```

---

### Step 3 — Install Flutter dependencies

```bash
flutter pub get
```

---

### Step 4 — Connect the app to your server

On **first launch**, the app shows an onboarding screen that walks you through connecting to your server:

1. Open the app
2. On the **"Connect to Your Server"** page, enter your server address (e.g. `http://192.168.1.5:8000`)
3. Tap **Test Connection** — you should see a green "Connected — models loaded and ready" message
4. Tap **Next** to set your daily calorie goal, then **Get Started**

If you need to change the server URL later, open the **hamburger menu → Settings → Server URL**.

#### Alternative: pass the URL at build time

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000
```

> **Android note:** When running on a physical Android device, the server must be on the same Wi-Fi network as the phone. The app defaults to `192.168.18.3:8000` for Android builds — override this via `--dart-define=API_BASE_URL=http://YOUR_LAN_IP:8000` or update it in Settings after launch.

---

### Step 5 — Run the app

```bash
# Android (USB debug or Wi-Fi ADB)
flutter run -d <device-id>

# List available devices
flutter devices

# Windows desktop
flutter run -d windows

# Chrome (web)
flutter run -d chrome
```

---

## Usage Guide

### Analysing a meal

1. Tap the **camera icon** to take a photo, or the **gallery icon** to pick one from your library
2. For better accuracy, tap **Add Photo** to add up to 3 angles of the same meal
3. Tap **Analyse** — the app sends the image(s) to the pipeline server and displays results within seconds
4. Review the per-item breakdown (food name, weight, calories, protein, carbs, fat, fibre)
5. Tap **Log This Meal** to save it to your history

### Navigation

All screens are accessible from the **hamburger menu (☰)** in the top-left corner:

| Screen | What it does |
|---|---|
| **Home** | Camera, analysis results, daily progress banner |
| **Meal History** | All logged meals grouped by date |
| **Weekly Stats** | 7-day calorie chart, macro breakdown, streak, best day |
| **TDEE Calculator** | Calculate your daily calorie target from your stats |
| **Settings** | Server URL, daily calorie goal |

### Setting your calorie goal

- During **onboarding**, enter a goal manually or use the built-in TDEE Calculator
- The TDEE Calculator asks for your age, weight, height, sex and activity level, then suggests targets for losing, maintaining or gaining weight — tap any row to apply it instantly
- You can recalculate any time via the hamburger menu → **TDEE Calculator**

---

## Project Architecture

```
calcore/
├── lib/
│   ├── main.dart                    # App entry — async onboarding check
│   ├── models/
│   │   ├── food_analysis.dart       # API response models (FoodItem, Nutrition …)
│   │   └── meal_log.dart            # Persisted log models
│   ├── providers/
│   │   ├── food_analysis_provider.dart   # Analysis state + server health polling
│   │   └── history_provider.dart         # Logs, goals, streak, weekly data
│   ├── screens/
│   │   ├── food_analysis_screen.dart  # Main camera/analysis screen
│   │   ├── history_screen.dart        # Logged meal history
│   │   ├── stats_screen.dart          # Weekly charts & streak
│   │   ├── tdee_screen.dart           # TDEE / BMR calculator
│   │   ├── settings_screen.dart       # Server URL & daily goals
│   │   └── onboarding_screen.dart     # First-launch onboarding
│   ├── services/
│   │   ├── food_api_service.dart      # HTTP client for the AI pipeline
│   │   └── history_service.dart       # SharedPreferences persistence
│   ├── widgets/
│   │   ├── app_drawer.dart            # Hamburger navigation drawer
│   │   ├── food_item_card.dart        # Per-food result card
│   │   ├── meal_summary_card.dart     # Total macros ring chart card
│   │   └── macro_ring.dart            # Animated macro donut chart
│   └── theme/
│       └── app_theme.dart             # Dark neon theme
└── screenshots/                       # App screenshots for README
```

---

## AI Pipeline

CalCore communicates with a local Python server that runs the full 6-stage detection pipeline:

```
Photo(s)
  └─► YOLOv8  ──── object detection ──────────────────► bounding boxes
        └─► FastSAM ── segmentation masks ──────────────► pixel regions
              └─► EfficientNet/CLIP ── classification ──► food labels
                    └─► DepthAnything V2 ── depth map ──► volume estimate
                          └─► USDA FoodData Central ────► nutrition data
```

The server exposes the following endpoints:

| Endpoint | Method | Description |
|---|---|---|
| `/analyze` | `POST` | Single image analysis (`multipart/form-data`, field `file`) |
| `/analyze_multi` | `POST` | Multi-image analysis (up to 3 images, field `files`) |
| `/health` | `GET` | Server health check — returns `{ "models_loaded": true }` |

Optional query parameters:

```
detection_conf=0.20       # YOLO detection confidence threshold (default 0.35)
classification_conf=0.60  # Classifier confidence threshold (default 0.60)
```

---

## Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management |
| `http` | REST API calls to the pipeline server |
| `image_picker` | Camera and gallery access |
| `shared_preferences` | Local persistence (logs, goals, settings) |
| `fl_chart` | Weekly calorie bar charts |
| `percent_indicator` | Animated progress bars |
| `shimmer` | Loading skeleton animation |
| `intl` | Date formatting |
| `share_plus` | Meal result sharing |
| `google_fonts` | Manrope typeface |
| `lottie` | Animated illustrations |

---

## Troubleshooting

**"Could not connect" on the onboarding screen**
- Make sure the CalCore Pipeline server is running (`python server.py` or equivalent)
- Confirm your phone/device is on the same Wi-Fi network as the server machine
- Check the IP address is correct — use `ipconfig` (Windows) or `ifconfig` (Mac/Linux) to find your machine's LAN IP
- Ensure your firewall allows inbound connections on port `8000`

**All macros show as 0**
- This means the server returned a response but the nutrition fields were empty — check the pipeline server logs for errors

**App shows "Offline" pill in the app bar**
- The server health check failed. Go to Settings and verify the server URL, then restart the server if needed.

**RenderFlex overflow on older/smaller devices**
- Report the issue at the [GitHub Issues](https://github.com/maazxo1/calcore/issues) page

---

## Related

| Repository | Description |
|---|---|
| [CalCore-Pipeline](https://github.com/maazxo1/CalCore-Pipeline) | The Python AI server powering CalCore — YOLOv8, FastSAM, EfficientNetV2, DepthAnything V2, USDA FoodData |

---

## License

All rights reserved © 2025 maazxo1
