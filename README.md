<div align="center">

  <img src="assets/icons/calcula.png" alt="Calcula App Icon" width="120" />

  # Calcula

  **A premium glassmorphism calculator built with Flutter**

  *Standard + Scientific • Voice Input • Scan to Solve • Customizable Themes*

</div>

---

## ✨ Overview

**Calcula** is a modern Flutter calculator app designed with a premium glass UI, smooth animations, and practical everyday features. It supports both standard and scientific calculations, keeps history locally on-device, and includes personalization options so the calculator feels like yours.

> Built for a clean, fast, and polished calculator experience.

---

## 📸 Screenshots

<div align="center">
  <img src="flutter_01.png" alt="Calcula Screenshot" width="320" />
</div>

> Tip: Add more screenshots (portrait, landscape, scientific mode, settings, voice/scan sheets) to showcase the full experience.

---

## 🚀 Features

### 🧮 Calculator
- **Standard mode** for everyday calculations
- **Scientific mode** with advanced functions (trig, logs, powers, roots, constants, factorial, etc.)
- **DEG / RAD** angle mode support
- **Memory functions** (MC, MR, M+, M−)
- **Calculation history** with reuse/copy support
- **Smart expression handling** and formatted results

### 🎙️ Voice Input (Standard Portrait)
- **Swipe right** on the keypad (or tap the hint) to start voice input
- Converts spoken math phrases (e.g. *"twelve plus five times three"*) into calculator input
- **Live listening UI** with premium pulse + waveform animations
- Shows recognized text feedback

### 📷 Scan to Solve (Standard Portrait)
- **Swipe left** on the keypad (or tap the hint) to scan a math problem
- Pick from **Camera** or **Gallery**
- Offline OCR pipeline using **Tesseract OCR** (with ML Kit fallback)
- Extracts a math expression and auto-evaluates it

### 🎨 Personalization & Settings
- **Theme modes**: Dark / Light / System
- **Accent colors** and **background gradients**
- **Typography customization** (font family, display font, scale, large labels)
- **Button/keypad customization** (style, radius, spacing, glass blur)
- **Interaction settings** (haptics, sound, animations, reduced motion)
- **History preferences** and reset options
- Settings are saved locally (SQLite)

### 💎 UI / UX
- Glassmorphism-inspired interface
- Smooth button press/pop animations
- Animated keypad/layout transitions
- Responsive layout for portrait and landscape use

---

## 🛠️ Tech Stack

- **Flutter** (Dart)
- **Riverpod** (state management)
- **SQLite / sqflite** (local persistence)
- **math_expressions** (expression evaluation)
- **speech_to_text** (voice input)
- **image_picker + google_mlkit_text_recognition + tesseract_ocr** (scan/OCR)
- **Google Fonts**

---

## 📂 Project Structure (High Level)

```text
lib/
  app/            # App entry/theme
  core/           # Shared utilities/constants
  database/       # SQLite database + migrations
  features/       # Feature modules (calculator, history, settings)
  shared/         # Shared models/widgets
assets/
  icons/          # App icon
  tessdata/       # OCR tessdata (Tesseract)
```

---

## ⚙️ Getting Started

### Prerequisites
- Flutter SDK installed
- Android Studio / VS Code (recommended)
- A device or emulator

### Run the app

```bash
flutter pub get
flutter run
```

### Windows note (plugins)
If Flutter reports plugin/symlink issues on Windows, enable **Developer Mode** and rebuild:

```powershell
start ms-settings:developers
flutter clean
flutter pub get
flutter run
```

---

## 🔐 Permissions (Features)

Depending on platform/device, these features may request permissions:

- **Microphone / Speech Recognition** → Voice input
- **Camera / Photos** → Scan math problems

> Some features require a full rebuild after adding plugins/permissions (not hot reload).

---

## ✅ Tests

```bash
flutter analyze
flutter test
```

---

## 📌 Notes

- Voice recognition accuracy depends on the device speech engine, microphone quality, and locale.
- OCR scan accuracy depends on image clarity and math complexity. Tesseract is offline but not math-specialized (complex handwritten equations may still be inaccurate).

---

## 👨‍💻 Developer

**Christian Barbosa (lightdarkmaster)**

- GitHub: https://github.com/lightdarkmaster
- Facebook: https://facebook.com/ChanNotDiff
- X (Twitter): https://x.com/ChanNotDiff

---

<div align="center">
  Made with Flutter 💙
</div>
