# ⏱️ FLOW Timer

<div align="center">

<img src="sito%20web/resources/app-icon.png" alt="FLOW Timer Logo" width="120">

**Train Like a Champion**

[![Flutter](https://img.shields.io/badge/Flutter-3.5+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![License](https://img.shields.io/badge/License-Proprietary-red?style=for-the-badge)](LICENSE)

_The ultimate interval timer for any workout_

[📱 Download](#download) • [✨ Features](#features) • [🏋️ Workouts](#workouts) • [📸 Screenshots](#screenshots)

</div>

---

## 🎯 About

**FLOW Timer** is a professional interval training app designed for athletes of all levels. Whether you're into HIIT, Kickboxing, CrossFit, Tabata, or any interval-based workout, FLOW Timer has you covered.

### Why FLOW Timer?

- 🎨 **Beautiful Dark UI** - Easy on the eyes, even in the gym
- 🔊 **Audio & Haptic Feedback** - Never miss a round change
- 📊 **Detailed Statistics** - Track your progress over time
- ☁️ **Cloud Sync** - Your data across all devices
- 🌍 **Multilingual** - Italian & English support
- 📴 **Works Offline** - No internet? No problem!

---

## ✨ Features

### ⏱️ Universal Timer

Fully customizable rounds, rest periods, and cycles. Perfect for any sport.

```
┌─────────────────────────────────────┐
│  WORK TIME        30 sec           │
│  REST TIME        10 sec           │
│  ROUNDS           10               │
│  CYCLES           3                │
│  CYCLE REST       60 sec           │
│                                     │
│  📊 TOTAL: 21 min 30 sec           │
└─────────────────────────────────────┘
```

### 🏆 12 Pre-built Workouts

| Category     | Workouts                                |
| ------------ | --------------------------------------- |
| **Tabata**   | Tabata Classic (20/10 x 8)              |
| **HIIT**     | HIIT 30/30, HIIT 45/15, Quick Burn 7min |
| **Cardio**   | Sprint Intervals, Cardio Endurance      |
| **Strength** | EMOM 10, Strength Circuit               |
| **Combat**   | Boxing Round 3min, Kickboxing HIIT      |
| **Other**    | Reflex Test, Stretch Flow               |

### ⚡ Reaction Game

Test and improve your reflexes with our interactive reaction time game. Compete against yourself and beat your records!

### 📈 Statistics & Progress

- Daily streak tracking 🔥
- Weekly activity charts
- Total workouts, rounds, and minutes
- Best reaction time records
- Achievements & badges

### 🎨 Custom Circuits

Create and save your own workout circuits:

- **Free users**: Up to 3 circuits
- **Premium users**: Unlimited circuits

---

## 🏋️ Workouts

<details>
<summary><b>⏱️ Tabata Classic</b></summary>

The original Tabata protocol:

- 20 seconds MAX effort
- 10 seconds rest
- 8 rounds (4 minutes total)

Perfect for: Burpees, Mountain Climbers, Squat Jumps

</details>

<details>
<summary><b>⚡ HIIT 30/30</b></summary>

Balanced high-intensity intervals:

- 30 seconds work
- 30 seconds rest
- 10 rounds

Perfect for: Sprints, Box Jumps, Kettlebell Swings

</details>

<details>
<summary><b>🥊 Boxing Round</b></summary>

Professional boxing round simulation:

- 3 minutes work
- 1 minute rest
- 3 rounds

Perfect for: Shadow Boxing, Bag Work, Footwork Drills

</details>

---

## 📸 Screenshots

<div align="center">

|                    Home                    |                    Timer                    |                    Stats                    |
| :----------------------------------------: | :-----------------------------------------: | :-----------------------------------------: |
| ![Home](sito%20web/resources/mockup-1.png) | ![Timer](sito%20web/resources/mockup-2.png) | ![Stats](sito%20web/resources/mockup-3.png) |

</div>

---

## 🛠️ Tech Stack

| Layer                | Technology                                |
| -------------------- | ----------------------------------------- |
| **Framework**        | Flutter 3.5+                              |
| **State Management** | Provider                                  |
| **Storage**          | SharedPreferences, Flutter Secure Storage |
| **Backend**          | PHP REST API                              |
| **Database**         | MySQL                                     |
| **Charts**           | FL Chart                                  |
| **Audio**            | AudioPlayers                              |
| **Animations**       | Flutter Animate                           |

---

## 📂 Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── workout.dart         # Workout definitions
│   ├── user.dart            # User model
│   └── stat.dart            # Statistics model
├── providers/                # State management
│   ├── auth_provider.dart   # Authentication
│   ├── timer_provider.dart  # Timer logic
│   ├── stats_provider.dart  # Statistics
│   └── ...
├── screens/                  # UI screens
│   ├── timer_screen.dart    # Main timer
│   ├── workout_screen.dart  # Workout list
│   ├── stats_screen.dart    # Statistics
│   └── ...
├── services/                 # Backend services
│   ├── api_service.dart     # HTTP client
│   ├── audio_service.dart   # Sound effects
│   └── ...
├── utils/                    # Utilities
│   ├── app_localizations.dart  # i18n
│   ├── theme.dart           # App theme
│   └── localized_workouts.dart # Workout translations
└── widgets/                  # Reusable widgets
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.5+
- Dart SDK 3.5+
- iOS: Xcode 15+
- Android: Android Studio / SDK 34+

### Installation

```bash
# Clone the repository
git clone https://github.com/RedNixer/Timer-Info.git
cd Timer-Info

# Install dependencies
flutter pub get

# Run on device/emulator
flutter run
```

### Build

```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release

# macOS
flutter build macos --release
```

---

## 🌍 Localization

FLOW Timer supports:

- 🇮🇹 **Italian** (default)
- 🇬🇧 **English**

All UI elements, workout names, descriptions, and instructions are fully translated.

---

## 📄 License

This project is proprietary software. All rights reserved.

---

## 📬 Contact

- **Email**: timerinfoitaly@gmail.com
- **Website**: [timerinfo.it](https://timerinfo.it)
- **GitHub**: [@RedNixer](https://github.com/RedNixer)

---

<div align="center">

Made with ❤️ for athletes everywhere

**© 2024-2026 FLOW Timer**

</div>
