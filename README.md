<div align="center">

# CalCore

### AI-Powered Nutrition Analysis

*Snap a photo of your meal — get precise calories and macros in seconds.*

![CalCore App](screenshots/1.jpeg)

</div>

---

## Overview

CalCore is a Flutter mobile app that analyses meals through photos using a local AI pipeline. Point your camera at any plate of food and the app returns a full nutritional breakdown — calories, protein, carbs, fat and fibre — per detected food item. Results are logged to a history with streak tracking, weekly charts, and a built-in TDEE calculator for personalised daily goals.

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
    <td align="center">Home & Analysis</td>
    <td align="center">Meal Results & Logging</td>
    <td align="center">Stats & History</td>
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

## Architecture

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

CalCore talks to a local Python server that runs the full detection pipeline:

```
Photo(s)
  └─► YOLOv8  ──── object detection ──────────────────► bounding boxes
        └─► FastSAM ── segmentation masks ──────────────► pixel regions
              └─► EfficientNet/CLIP ── classification ──► food labels
                    └─► DepthAnything V2 ── depth map ──► volume estimate
                          └─► USDA FoodData Central ────► nutrition data
```

The server exposes two endpoints used by the app:

| Endpoint | Method | Description |
|---|---|---|
| `/analyze` | `POST` | Single image analysis (`multipart/form-data`, field `file`) |
| `/analyze_multi` | `POST` | Multi-image analysis (up to 3, field `files`) |
| `/health` | `GET` | Server health check — returns `{ "models_loaded": true }` |

Optional query parameters for both analyse endpoints:

```
detection_conf=0.20       # YOLO detection confidence threshold (default 0.35)
classification_conf=0.60  # Classifier confidence threshold (default 0.60)
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.10
- Dart ≥ 3.0
- The CalCore Python AI server running and reachable on your local network

### 1. Clone the repository

```bash
git clone https://github.com/maazxo1/calcore.git
cd calcore
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure the server URL

**Option A — Onboarding (recommended)**
On first launch the app shows an onboarding screen where you enter your server URL and test the connection.

**Option B — Environment variable at build time**
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000
```

**Option C — Settings screen**
Open the hamburger menu → Settings → Server URL.

### 4. Run the app

```bash
# Android (USB or Wi-Fi debug)
flutter run -d <device-id>

# Windows desktop
flutter run -d windows

# Chrome (web)
flutter run -d chrome
```

> **Android note:** The app defaults to `192.168.18.3:8000` for Android real-device builds. Override this with `--dart-define=API_BASE_URL_ANDROID_LAN=http://YOUR_IP:8000` or change it in Settings after launch.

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

## License

MIT © 2025 maazxo1
