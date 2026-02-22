# 🚗 DrivePass Kiosk — Flutter Project

A modern, dark-themed, Windows kiosk application for driving license applications.
Built with Flutter, Riverpod, GoRouter, ML Kit, and Camera.

---

## 📁 Project Structure

```
drivepass_kiosk/
├── pubspec.yaml
├── lib/
│   ├── main.dart                          ← Entry point, fullscreen + kiosk init
│   │
│   ├── router/
│   │   └── app_router.dart                ← GoRouter config, route constants
│   │
│   ├── theme/
│   │   └── app_theme.dart                 ← Colors, gradients, TextStyles, ThemeData
│   │
│   ├── models/
│   │   └── session_model.dart             ← SessionModel, OcrData, LicenseType, AppLanguage
│   │
│   ├── state/
│   │   ├── session_provider.dart          ← Riverpod StateNotifier for session
│   │   └── inactivity_provider.dart       ← Inactivity timer (90s → auto reset)
│   │
│   ├── services/
│   │   ├── camera_service.dart            ← Camera init, face detection, capture
│   │   ├── ocr_service.dart               ← ML Kit OCR text extraction + parser
│   │   └── api_service.dart               ← Dio HTTP POST submission
│   │
│   ├── utils/
│   │   └── kiosk_mode.dart                ← Block system keys, fullscreen enforcement
│   │
│   ├── widgets/                           ← Shared reusable widgets
│   │   ├── kiosk_scaffold.dart            ← Shell: TopBar + StepBar + Chatbot + InactivityStrip
│   │   ├── ambient_background.dart        ← Grid painter + animated glowing orbs
│   │   ├── top_bar.dart                   ← Logo + live clock
│   │   ├── step_progress_bar.dart         ← 6-step animated progress bar
│   │   ├── buttons.dart                   ← PrimaryButton, SecondaryButton, SuccessButton, KioskFooter
│   │   └── chatbot_widget.dart            ← Floating AI chatbot FAB + panel
│   │
│   └── screens/
│       ├── welcome/
│       │   └── welcome_screen.dart        ← Animated emblem, floating touch button
│       ├── language/
│       │   └── language_screen.dart       ← 6-language grid selection
│       ├── face_capture/
│       │   └── face_capture_screen.dart   ← Camera + ML Kit face detection + oval overlay
│       ├── face_review/
│       │   └── face_review_screen.dart    ← Full-res face photo review
│       ├── id_capture/
│       │   └── id_capture_screen.dart     ← Camera + document detection + gold frame
│       ├── ocr_review/
│       │   └── ocr_review_screen.dart     ← Editable OCR-extracted fields
│       ├── application_form/
│       │   └── application_form_screen.dart ← License type, contact, declarations
│       ├── final_review/
│       │   └── final_review_screen.dart   ← Full summary + API submission
│       └── success/
│           └── success_screen.dart        ← Reference ID + 30s countdown reset
│
└── assets/
    ├── images/        ← Static images
    ├── lottie/        ← Optional Lottie animations
    └── fonts/         ← Rajdhani font family (download separately)
```

---

## 🛠️ Setup Instructions

### 1. Install dependencies
```bash
flutter pub get
```

### 1.1. Install packages for Backend
pip install mediapipe fastapi uvicorn opencv-python numpy pillow python-multipart

### 2. Add Rajdhani fonts
Download Rajdhani from [Google Fonts](https://fonts.google.com/specimen/Rajdhani),
place the `.ttf` files in `assets/fonts/`:
```
assets/fonts/Rajdhani-Light.ttf
assets/fonts/Rajdhani-Regular.ttf
assets/fonts/Rajdhani-Medium.ttf
assets/fonts/Rajdhani-SemiBold.ttf
assets/fonts/Rajdhani-Bold.ttf
```

### 3. Create asset directories
```bash
mkdir -p assets/images assets/lottie assets/fonts
```

### 4. Configure the API endpoint
In `lib/services/api_service.dart`, replace:
```dart
static const String _baseUrl = 'https://api.yourbackend.com/v1';
```

### 5. Run on Windows
```bash
flutter run -d windows
```

### 5.5. Run Backend - Python
```python
uvicorn main:app --host 0.0.0.0 --port 8000
```

### 6. Build release
```bash
flutter build windows --release
```

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `go_router` | Declarative navigation |
| `camera` | Camera stream access |
| `google_mlkit_face_detection` | Real-time face validation |
| `google_mlkit_text_recognition` | OCR from ID card images |
| `window_manager` | Fullscreen + kiosk window control |
| `dio` | HTTP API calls |
| `flutter_animate` | UI animations |
| `google_fonts` | Outfit + Space Mono fonts |
| `uuid` | Session ID generation |

---

## 🔄 App Flow

```
Welcome → Language → Face Capture → Face Review →
ID Capture → OCR Review → Application Form →
Final Review → [API Submit] → Success → (30s) → Welcome
```

---

## 🔒 Kiosk Security

- `window_manager` enforces fullscreen + always-on-top
- `KioskMode.enable()` blocks: `Alt+F4`, `Ctrl+Alt+Del`, `Win`, `Alt+Tab`, `Ctrl+Esc`
- 90-second inactivity timer auto-resets to Welcome screen
- Session data cleared on every reset (no data leakage)
- API calls use HTTPS (configure your backend accordingly)

---

## 🎨 Design System (`AppTheme`)

| Token | Value |
|---|---|
| `bgVoid` | `#050810` – deepest background |
| `accentPrime` | `#00D4FF` – cyan primary |
| `accentGold` | `#FFC44D` – gold (ID scan) |
| `accentSuccess` | `#00FFA3` – green success |
| `accentDanger` | `#FF4D6D` – red error |
| Font: Display | `Rajdhani` |
| Font: Body | `Outfit` |
| Font: Mono | `Space Mono` |

---

## ⚙️ Configuration

| Setting | Location | Default |
|---|---|---|
| Inactivity timeout | `inactivity_provider.dart` | 90 seconds |
| Face hold duration | `face_capture_screen.dart` | 2 seconds |
| API base URL | `api_service.dart` | Replace with your URL |
| Countdown after submit | `success_screen.dart` | 30 seconds |
| Device ID | `final_review_screen.dart` | `KIOSK-TERMINAL-01` |
