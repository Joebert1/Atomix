<p align="center">
  <img src="docs/images/logo.png" alt="ATOMIX logo" width="440">
</p>

<h1 align="center">ATOMIX</h1>

<p align="center"><b>Rearrange. Balance. Understand.</b></p>

<p align="center">
  An offline-first Android learning app that helps Grade 10 students master
  chemical formulas, counting atoms, and balancing chemical equations through
  short guided lessons, hands-on practice, games, and instant feedback.
</p>

---

## Table of Contents

- [About ATOMIX](#about-atomix)
- [Features](#features)
- [Installation Guide (Android APK)](#installation-guide-android-apk)
- [Getting Started](#getting-started)
- [Detailed User Guide](#detailed-user-guide)
- [Offline Functionality](#offline-functionality)
- [Screenshots](#screenshots)
- [System Requirements](#system-requirements)
- [Troubleshooting](#troubleshooting)
- [Technology Stack](#technology-stack)
- [Developer Setup](#developer-setup)
- [Project Structure](#project-structure)
- [Project Credits](#project-credits)
- [License](#license)

---

## About ATOMIX

ATOMIX is an educational mobile application built for Grade 10 chemistry.
It focuses on one foundational skill chain: **reading chemical formulas →
counting atoms correctly → understanding the Law of Conservation of Mass →
balancing chemical equations.**

Many students struggle with balancing equations because they memorize steps
without understanding *why* atoms must be equal on both sides, confuse
**subscripts** (small numbers inside a formula) with **coefficients** (big
numbers in front), and get no immediate feedback when they practice on paper.
ATOMIX addresses these problems by:

- Breaking the topic into **10 short guided sessions** that build on each other.
- Showing **live atom counts** while students adjust coefficients, so they can
  *see* why an equation is balanced or not.
- Giving **instant feedback and graduated hints** instead of just marking answers.
- Providing a searchable **periodic table** and an **offline helper** students
  can consult anytime — even without an internet connection.
- Saving progress (mastery, points, and stars) **on the device** so students
  can continue where they left off.

ATOMIX is designed to be used in class, during independent study, or as a
review tool before assessments. No account, login, or internet connection is
required.

---

## Features

| # | Feature | What it does |
|---|---------|--------------|
| 1 | **Home Dashboard** | Your starting point: continue your last lesson, view mastery/points/stars, and open any module. |
| 2 | **Learn Module** | 10 guided sessions from chemical symbols to a mastery challenge. |
| 3 | **Practice Module** | Balance equations with coefficient controls, live atom counts, and hints. |
| 4 | **Balance Game** | 40 challenges across 4 difficulty levels using a visual balance scale. |
| 5 | **Mini Games** | 5 short offline games: Count the Atoms, Coefficient Challenge, Reaction Match, Fix the Equation, and Balance the Scale. |
| 6 | **Quiz** | 10-question multiple-choice quiz with explanations for every answer. |
| 7 | **Periodic Table** | All 118 elements with search, category filters, and zoomable/pannable view. |
| 8 | **AI Helper** | Built-in offline helper that answers chemistry questions and checks equations you type. |
| 9 | **Progress** | Mastery percentage, total points, and stars earned across all activities. |

### 1. Home Dashboard

The dashboard shows a **Continue Learning** card that resumes your current or
next unfinished lesson, a summary of your **mastery, points, and stars**, and
an **Explore Modules** grid with Learn, Practice, Balance Game, Mini Games,
Quiz, Periodic Table, and AI Helper. Music and sound-effect toggles plus an
Audio Settings button are available at the top of the screen.

### 2. Learn Module ("Discussion")

Ten sessions in order — each one moves through **Learn → Explore → Simulate →
Play** stages with interactive activities and score feedback:

1. Chemical Formulas and Symbols — *Reading the letters and numbers*
2. Counting Atoms — *Count, do not guess*
3. Subscripts and Coefficients — *The rule that saves your score*
4. Rearrangement of Atoms — *Nothing is created, nothing is destroyed*
5. Chemical Reactions — *Reactants become products*
6. Law of Conservation of Mass — *Nothing is lost*
7. Introduction to Balancing — *Make the atoms equal on both sides*
8. Balancing Simple Equations — *Two elements, one product*
9. Balancing Complex Equations — *More elements, more careful counting*
10. Mastery Challenge — *Atom Guardian Final Arena*

Completed sessions are marked, and your progress bar shows how many of the
10 sessions you have finished.

### 3. Practice Module

Practice balancing with **coefficient steppers** (+ / − buttons). The app
counts atoms on both sides live and highlights which element is unbalanced.
Choose a difficulty — **Easy, Medium, or Hard** — and solve a round of
10 problems. The **Hint** button gives progressively more specific help.

### 4. Balance Game

A visual **balance scale** shows molecules on both sides. Adjust coefficients
until the scale balances. There are **40 challenges**: 10 for each difficulty
(**Easy, Medium, Hard, Expert**), with hints available when you are stuck.

### 5. Mini Games

Five quick games for extra practice, all fully offline:

- **Balance the Scale** — balance equations on a scale (40 challenges).
- **Count the Atoms** — practice counting atoms in formulas.
- **Coefficient Challenge** — find the coefficient that balances an equation.
- **Reaction Match** — match equations with their correct descriptions.
- **Fix the Equation** — spot and correct the error in an equation.

### 6. Quiz

Test yourself with **10 multiple-choice questions** covering balancing
equations, vocabulary (reactants/products), counting atoms, conservation of
mass, and subscripts vs. coefficients. Every question includes an explanation
after you answer, and your score is saved to your progress.

### 7. Periodic Table

Explore all **118 elements** in an interactive grid:

- **Search** by element name, symbol, or atomic number.
- **Filter by category** (e.g., Alkali Metal, Noble Gas, Nonmetal).
- **Pan and pinch** to zoom across all 18 groups, or tap **Fit All**.
- **Tap any element** to view its details (symbol, name, atomic number,
  atomic mass, group, period, and category).

### 8. AI Helper

An offline helper built into the app ("Offline answers"). Tap one of the
**8 suggested topics** (chemical equation, reactant, product, coefficient,
subscript, counting atoms, why subscripts cannot change, conservation of
mass) or type your own question. You can also **type an equation** such as
`H2 + O2 -> H2O` and the helper will tell you whether it is balanced and
guide you with hints. Adjust the **Hint Level** (1 Basic, 2 Specific,
3 Direct) to control how much help you get.

### 9. Progress

Your **overall mastery percentage**, **total points**, and **stars** earned
from lessons, practice, games, and quizzes are tracked and shown on the
dashboard and the Progress screen.

---

## Installation Guide (Android APK)

> **📱 [Download ATOMIX for Android](https://drive.google.com/file/d/1B7ExPke7KKjtCswH4-qMYLgtkcbLbWMq/view?usp=drive_link)**
>
> The download is a demonstration/debug build hosted on Google Drive. The APK
> is intentionally **not** stored in this Git repository because of its size.

**Steps:**

1. Open the download link above on your Android phone.
2. Tap **Download** in Google Drive and wait for the APK file to finish downloading.
3. Open the downloaded file (usually in your notification shade or **Files > Downloads**).
4. If Android asks for permission, allow installation from the relevant source
   (e.g., your browser or Files app) — *Settings > Apps > Special app access >
   Install unknown apps* — then go back and continue.
5. Tap **Install** and wait for the installation to complete.
6. Tap **Open** to launch ATOMIX.

No account or internet connection is needed after the APK is installed.

---

## Getting Started

1. **Launch ATOMIX** from your app drawer. You will see the splash screen,
   then the Home Dashboard.
2. **Explore the dashboard:** the *Continue Learning* card resumes your last
   lesson; the mastery/points/stars cards show your overall progress.
3. **Use the bottom navigation bar** to switch between **Home**, **Learn**,
   **Practice**, **Quiz**, and **AI Helper** anytime.
4. **Open a module** from the *Explore Modules* grid (Balance Game, Mini
   Games, and Periodic Table open as full screens).
5. **Turn sound on/off** with the music-note and speaker icons at the top of
   the Home screen, or open **Audio Settings** (tune icon) for more options.
6. Start with **Session 1** in the Learn module if you are new, or jump
   straight into **Practice** if you already know the basics.

---

## Detailed User Guide

### Learn Module — step by step

1. Tap **Learn** on the Home dashboard (or the Learn tab in the bottom bar).
2. The *Discussion* screen lists all 10 sessions with a progress card on top.
3. Tap any session card to open it. Sessions are best done in order (1 → 10).
4. Follow each stage: **Learn** (read the idea), **Explore** (interact),
   **Simulate** (try it yourself), **Play** (answer challenges).
5. Finish all activities in the session to earn points and mark it complete.
6. Your completed sessions are saved automatically — come back anytime and
   tap **Continue Learning** on the Home screen to resume.

### Practice Module — step by step

1. Tap **Practice**.
2. Choose a difficulty: **Easy**, **Medium**, or **Hard**.
3. For each equation, use the **+ and − coefficient controls** to change the
   big numbers in front of each substance. **Never change subscripts** —
   they are part of the formula.
4. Watch the live atom counts: when every element has the same number of
   atoms on both sides, the equation is balanced.
5. Tap **Hint** if you are stuck — hints guide you from "count the atoms"
   to the specific element that is unbalanced.
6. Submit/check your answer to score points and move to the next problem
   (10 problems per round).

### Balance Game — step by step

1. Tap **Balance Game** on the Home dashboard.
2. Pick a difficulty (Easy, Medium, Hard, or Expert — 10 challenges each).
3. Adjust the coefficients so both sides of the **balance scale** hold the
   same number of atoms for every element.
4. Use **Hint** when needed, then confirm your balanced equation.
5. Complete challenges to earn points toward your total.

### Mini Games — step by step

1. Tap **Mini Games** on the Home dashboard.
2. Choose a game: **Balance the Scale**, **Count the Atoms**,
   **Coefficient Challenge**, **Reaction Match**, or **Fix the Equation**.
3. Read the short instruction on the game screen, then play using the
   on-screen controls (choices, steppers, or matching cards).
4. Instant feedback tells you if each answer is correct; correct answers
   earn points.

### Quiz — step by step

1. Tap **Quiz** (Home grid or bottom navigation bar).
2. Read each question and select one of the four choices. Some questions
   show equation options — pick the balanced one.
3. Read the **explanation** shown after answering to understand why.
4. Finish all 10 questions to see your score; it is added to your progress.

### Periodic Table — step by step

1. Tap **Periodic Table** on the Home dashboard.
2. **Search** using the search bar (try "carbon", "Fe", or "26").
3. **Filter** by tapping a category chip (All, Alkali Metal, Noble Gas, …).
4. **Pan** by dragging and **pinch** to zoom; tap **Fit All** to reset the view.
5. **Tap any element tile** to open its details dialog.

### AI Helper — step by step

1. Tap **AI Helper** (Home grid or bottom navigation bar).
2. Tap a **suggested question**, or type your question in *"Ask a question…"*
   and tap send. Try keywords like *coefficient*, *subscript*, or *count atoms*.
3. To check an equation, type it using `->` or `=` — for example
   `2H2 + O2 -> 2H2O` — and send it.
4. Set the **Hint Level** before asking: **1 (Basic)** gives a gentle nudge,
   **2 (Specific)** names the unbalanced element, **3 (Direct)** explains
   exactly what to adjust.

### Audio Settings — step by step

1. On the Home screen, tap the **tune icon** (top-right) — or the audio icon
   in the app header on other screens.
2. Toggle **Sound Effects** and **Music** on or off; use **Preview** to hear
   a sample sound.
3. Settings are saved on your device and apply immediately.

---

## Offline Functionality

ATOMIX works **fully offline** after installation. This was verified in the
source code:

- The app contains **no network code and no internet permission** — all
  lessons, questions, games, and helper answers are built into the app.
- The **AI Helper** answers from a built-in knowledge base stored in the app;
  it does not contact any server.
- Your **progress** (completed sessions, points, stars, mastery) is saved
  locally on your device using `shared_preferences`, and your **audio
  settings** are saved the same way. Progress persists between sessions
  without an account.
- An internet connection is required **only once**, to download the APK
  during installation.

---

## Screenshots

Real screenshots captured from the running ATOMIX app:

<p>
  <img src="docs/images/home.png" alt="ATOMIX Home Dashboard" width="240">
  <img src="docs/images/learn.png" alt="ATOMIX Learn sessions list" width="240">
  <img src="docs/images/practice.png" alt="ATOMIX Practice module" width="240">
</p>
<p>
  <img src="docs/images/balance-game.png" alt="ATOMIX Balance Game" width="240">
  <img src="docs/images/quiz.png" alt="ATOMIX Quiz" width="240">
  <img src="docs/images/periodic-table.png" alt="ATOMIX Periodic Table" width="240">
</p>
<p>
  <img src="docs/images/ai-helper.png" alt="ATOMIX AI Helper" width="240">
  <img src="docs/images/mini-games.png" alt="ATOMIX Mini Games hub" width="240">
  <img src="docs/images/progress.png" alt="ATOMIX Progress screen" width="240">
</p>

---

## System Requirements

| Requirement | Details |
|-------------|---------|
| **Operating system** | Android 7.0 (API level 24) or newer |
| **App version** | 1.0.0+1 |
| **Application ID** | `com.atomix.atomix` |
| **Internet** | Not required (only to download the APK) |
| **Account** | None — progress is stored on-device |
| **Supported layouts** | Phones and tablets (responsive layouts) |

The app is built with Flutter's default Android configuration
(compile/target SDK 36). Older Android versions below 7.0 are not supported
by the current build.

---

## Troubleshooting

**"Install blocked" / "Installation prevented"**

- Android blocks installs from unknown sources by default. Go to
  *Settings > Apps > Special app access > Install unknown apps*, select the
  app you downloaded the APK with (browser or Files), and allow installation.
  Then open the APK again and tap **Install**.

**"App not installed" error**

- An older ATOMIX build signed with a different key may already be on your
  phone. Uninstall the old version, then install the new APK.
- Also make sure you have enough free storage space and that your phone runs
  Android 7.0 or newer.

**Download link does not open / download fails**

- Check your internet connection and any download restrictions in the Drive
  app. Try opening the link in your browser instead of the Drive app.

**The app closes unexpectedly**

- Close the app completely and reopen it.
- If it keeps closing, uninstall and reinstall using the APK above. Note:
  reinstalling after uninstalling may reset locally saved progress.

**No sound / music**

- Check the music-note and speaker icons at the top of the Home screen.
- Open **Audio Settings** (tune icon) and make sure Music and Sound Effects
  are enabled, then tap **Preview** to test.
- Make sure your phone's media volume is up and silent/Do Not Disturb is off.

**My progress disappeared**

- Progress is stored only on your device. Clearing the app's storage,
  uninstalling the app, or switching phones will remove it. Avoid
  "Clear storage" if you want to keep your mastery, points, and stars.

**Text looks too small or large**

- ATOMIX uses responsive layouts for phones and tablets. You can also adjust
  your Android *Display size* / *Font size* settings — the app follows
  system text scaling.

---

## Technology Stack

| Layer | Technology |
|-------|------------|
| **Framework** | Flutter 3.41.9 (stable channel) |
| **Language** | Dart 3.11.5 (SDK constraint `^3.11.5`) |
| **UI** | Material Design widgets with a custom ATOMIX theme, responsive phone/tablet layouts |
| **Chemistry engine** | Custom Dart engine in `lib/chemistry/` — formula parser, equation balancer (exact rational arithmetic), and validator |
| **Local storage** | `shared_preferences` ^2.5.6 (progress + audio settings) |
| **Audio** | `audioplayers` ^6.7.1 (background music + sound effects from bundled assets) |
| **Icons** | `cupertino_icons` ^1.0.8 + Material Icons |
| **Android build** | Gradle with Android Gradle Plugin 8.11.1, Kotlin 2.2.20, Java 17 |
| **Linting** | `flutter_lints` ^6.0.0 (`analysis_options.yaml`) |
| **Testing** | `flutter_test` — unit, widget, and golden/UI verification tests under `test/` |

App dependencies are declared in [`pubspec.yaml`](pubspec.yaml); exact
resolved versions are locked in [`pubspec.lock`](pubspec.lock).

---

## Developer Setup

**Prerequisites:** Flutter SDK (3.41.9 or a compatible version with Dart
3.11.5) and the Android SDK with platform tools. Run `flutter doctor` to
verify your setup.

```bash
# 1. Clone the repository
git clone https://github.com/Joebert1/ATOMIX.git
cd ATOMIX

# 2. Get dependencies
flutter pub get

# 3. Run on a connected device or emulator
flutter run

# 4. Run the test suite
flutter test

# 5. Build a release APK
flutter build apk --release
```

> **Note for developers:** the release build in
> `android/app/build.gradle.kts` currently uses the debug signing config so
> `flutter run --release` works out of the box for class demonstrations.
> Configure your own upload keystore before publishing a production release.

---

## Project Structure

```
ATOMIX/
├── README.md                  # This guide
├── .gitignore
├── pubspec.yaml               # App name, version, dependencies, assets
├── pubspec.lock               # Locked dependency versions
├── analysis_options.yaml      # Dart analyzer / lint rules
├── lib/
│   ├── main.dart              # App entry point (storage + audio init)
│   ├── app/                   # App widget, routes, theme, main screen shell
│   ├── chemistry/             # Formula parser, balancer, validator, models
│   ├── core/                  # Audio, constants, storage, responsive layout
│   ├── features/
│   │   ├── home/              # Home dashboard + widgets
│   │   ├── learn/             # Learn session list ("Discussion")
│   │   ├── practice/          # Practice balancing module
│   │   ├── balance_game/      # Balance Game
│   │   ├── mini_games/        # Mini games hub + 4 game screens
│   │   ├── quiz/              # 10-question quiz
│   │   ├── periodic_table/    # 118-element interactive table
│   │   ├── helper/            # Offline AI Helper (chat + equation checker)
│   │   ├── sessions/          # 10 TPI sessions and interactive activities
│   │   ├── progress/          # Progress tracking (points, stars, mastery)
│   │   └── splash/            # Splash screen
│   └── widgets/               # Shared UI: header, cards, buttons, scale, nav
├── assets/
│   ├── images/                # Logo images
│   ├── backgrounds/           # App background artwork
│   ├── audio/                 # Background music + sound effects (MP3)
│   ├── icons/                 # (reserved for icon assets)
│   └── data/                  # (reserved for data assets)
├── android/                   # Android platform project (applicationId: com.atomix.atomix)
├── test/                      # Unit, widget, and UI/golden verification tests
└── docs/
    └── images/                # README screenshots + logo (docs/images/*.png)
```

> Build outputs (`build/`), generated files (`.dart_tool/`,
> `.flutter-plugins-dependencies`), IDE files, and local signing files are
> excluded via `.gitignore` and are never committed. The distributed APK is
> hosted externally on Google Drive (see [Installation Guide](#installation-guide-android-apk)).

---

## Project Credits

**Development Team: ATOMIX Development Team**

ATOMIX was developed as an educational mobile application to support Grade 10
chemistry learning — specifically chemical formulas, atom counting, and
balancing chemical equations.

---

## License

Licensing information for this project has not yet been specified. No LICENSE
file is currently included in this repository. Please contact the development
team before reusing or redistributing the code or assets.
