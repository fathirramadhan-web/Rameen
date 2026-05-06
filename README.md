<p align="center">
  <img src="assets/icon/rameen_icon.png" width="96" height="96" alt="Rameen App Icon" />
</p>

<h1 align="center">Rameen</h1>

<p align="center">
  <strong>Japanese Language &amp; JLPT (N5–N1) Mastery App powered by Rust Native FFI + Flutter</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Rust-FFI%20Core-D94826?style=flat-square&logo=rust&logoColor=white" alt="Rust FFI Core" />
  <img src="https://img.shields.io/badge/Flutter-3.29%2B-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android%20(arm64%20%7C%20x86__64)-267D52?style=flat-square&logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/JLPT-N5%20%E2%80%93%20N1-E89B2D?style=flat-square" alt="JLPT N5-N1" />
</p>

---

## Overview

**Rameen** is an **offline-first** Japanese language learning and **JLPT (N5–N1)** exam preparation mobile app built with a clear separation between a modern **Flutter** interface (styled with the custom *Ramen Warm Terracotta* theme) and a native **Rust core engine (`rameen_core`)** connected via `dart:ffi`.

All core Japanese processing—Hiragana/Katakana ↔ Romaji transliteration, cross-script fuzzy search, **SM-2 Spaced Repetition** scheduling, official-style `/180` JLPT scaled exam scoring, and offline Japanese conversation evaluation—runs natively inside `librameen_core.so` without requiring an external backend.

---

## App Screenshots

<p align="center">
  <table>
    <tr>
      <td align="center">
        <img src="docs/screenshots/onboarding.png" width="210" alt="Rameen Onboarding" /><br />
        <sub><b>Onboarding &amp; Goal Picker</b></sub>
      </td>
      <td align="center">
        <img src="docs/screenshots/home.png" width="210" alt="Home Mountain Climb Map" /><br />
        <sub><b>Home — Sunset Mountain Climb</b></sub>
      </td>
      <td align="center">
        <img src="docs/screenshots/library.png" width="210" alt="Library Wordbooks" /><br />
        <sub><b>Library (ことば) &amp; Wordbooks</b></sub>
      </td>
    </tr>
    <tr>
      <td align="center">
        <img src="docs/screenshots/playground.png" width="210" alt="Playground Radio and Arcade" /><br />
        <sub><b>Playground — Radio &amp; Arcade</b></sub>
      </td>
      <td align="center">
        <img src="docs/screenshots/talk.png" width="210" alt="AI Talk Roleplay" /><br />
        <sub><b>AI Talk Roleplay Tutor</b></sub>
      </td>
      <td align="center">
        <img src="docs/screenshots/mock_test.png" width="210" alt="JLPT Mock Test Suite" /><br />
        <sub><b>JLPT Mock Test Suite</b></sub>
      </td>
    </tr>
    <tr>
      <td align="center" colspan="3">
        <img src="docs/screenshots/profile.png" width="210" alt="Profile and Pixel Avatar" /><br />
        <sub><b>Profile, Pixel Avatar Studio &amp; Stamp Collection</b></sub>
      </td>
    </tr>
  </table>
</p>

---

## Application User Flow

```mermaid
flowchart TD
    Start([Launch Rameen]) --> CheckOnboard{Onboarding Completed?}
    CheckOnboard -- No --> Onboard[Onboarding: Choose Study Goal]
    Onboard --> Auth[Auth Sheet / Local Sign-Up & Log In]
    Auth --> Shell[Main Shell — 6 Primary Tabs]
    CheckOnboard -- Yes --> Shell

    Shell --> T1[Home: Mt. Fuji Sunset Climb Map]
    Shell --> T2[Library: Wordbooks & Community Lists]
    Shell --> T3[Playground: Rameen Radio & 3 Arcade Games]
    Shell --> T4[Talk: AI Roleplay Tutor]
    Shell --> T5[Mock Test: JLPT Exam Simulator]
    Shell --> T6[Profile: Pixel Avatar, Posts, Stamps & Settings]

    T1 --> LevelChap[Select JLPT Level N5–N1 & Chapter]
    T1 --> DrillBrief[Lesson Briefing & Right-to-Left Gojuon Chart]
    DrillBrief --> DrillQuiz[Interactive Quiz + Ask AI + XP]
    DrillQuiz --> SyncProgress[(Sync XP, Streak, Learned/Missed Words & Stamps)]

    T2 --> Search[Rust FFI Fuzzy Search: Kanji / Kana / Romaji]
    T2 --> Flashcard[Native Rust SM-2 Flashcard Session]
    Flashcard --> SyncProgress

    T3 --> Radio[Rameen Radio Player + Synced Transcript + Floating Mini Bar]
    T3 --> Arcade[Kana Invaders / Kotoba Dash / Kanji Maze]
    Arcade --> SyncProgress

    T4 --> TalkChat[Roleplay Chat + 3 Trackable Conversation Goals]
    TalkChat --> EvalEngine{Gemini API Key Set?}
    EvalEngine -- No --> RustTalk[Offline Rust FFI Evaluator & Tutor]
    EvalEngine -- Yes --> CloudTalk[Gemini 2.0 Flash + Rust FFI Scoring]

    T5 --> ExamRun[Exam 90m / Untimed Practice / Mini Mock 10m]
    ExamRun --> RustGrade[Rust FFI Official 180-Point Scaled Grading]
    RustGrade --> Report[Score Report, Section Breakdown & Answer Review]
```

---

## System Architecture (Rust + Flutter FFI)

Rameen follows a clean layered architecture where Flutter handles UI rendering, navigation, custom painters, and local persistence, while Rust executes Japanese NLP utilities, spaced repetition math, and exam analytics natively via **C-ABI FFI**.

```mermaid
flowchart LR
    subgraph Flutter ["Flutter Presentation & State Layer (Dart)"]
        UI[Screens & Custom Painters<br/>Home, Library, Playground, Talk, Mock, Profile]
        State[AppState ChangeNotifier<br/>Persistent User Progress & Radio Ticker]
        Prefs[(SharedPreferences<br/>Local Storage)]
        Bridge[RustCoreBridge<br/>lib/core/rust_bridge.dart<br/>dart:ffi]
    end

    subgraph Native ["Rust Core Engine (librameen_core.so)"]
        FFI[C-ABI Exports<br/>rust/src/lib.rs]
        Kana[kana.rs<br/>Kana ↔ Romaji &amp; Fuzzy Search]
        SRS[srs.rs<br/>SM-2 Spaced Repetition]
        JLPT[jlpt.rs<br/>Scaled 180 JLPT Scorer]
        Talk[talk.rs<br/>Offline Japanese Evaluator]
    end

    subgraph OptionalCloud ["Optional External Service"]
        Gemini[Gemini 2.0 Flash REST API<br/>via Settings API Key]
    end

    UI <--> State
    State <--> Prefs
    UI --> Bridge
    Bridge <== "C-ABI FFI<br/>(arm64-v8a & x86_64)" ==> FFI
    FFI --> Kana
    FFI --> SRS
    FFI --> JLPT
    FFI --> Talk
    UI -. "Optional (when API key is set)" .-> Gemini
```

### Native FFI Contract (`librameen_core.so`)

All heap-allocated strings returned from Rust cross the FFI boundary as `*mut c_char` and are freed cleanly on the Dart side using `rameen_free_string`.

| C-ABI Symbol | Rust Module | Responsibility |
| :--- | :--- | :--- |
| `rameen_core_version()` | `lib.rs` | Returns the native core engine version string (`rameen-core 1.0.0 (Rust FFI)`). |
| `rameen_kana_to_romaji(ptr)` | `kana.rs` | Converts Hiragana/Katakana (including yōon digraphs, sokuon `っ`, and long vowels `ー`) into Romaji. |
| `rameen_romaji_to_hiragana(ptr)` | `kana.rs` | Converts Romaji input into Hiragana in real time for conversation input and search. |
| `rameen_matches_query(q, jp, rd, mn)` | `kana.rs` | Performs cross-script fuzzy matching across Kanji, Kana, Romaji, and EN/ID meanings. |
| `rameen_sm2_review_json(json)` | `srs.rs` | Computes the next review interval, ease factor, and mastery percentage using the SM-2 algorithm. |
| `rameen_score_mock_exam_json(json)` | `jlpt.rs` | Computes `/180` scaled JLPT scores, N5–N1 pass/fail thresholds, grade badge, pace, and study advice. |
| `rameen_evaluate_talk_turn_json(json)` | `talk.rs` | Evaluates user Japanese sentences offline (politeness `です/ます`, particles, accuracy/grammar/naturalness scores) and returns a tutor reply. |
| `rameen_arcade_calc_points(base, combo, bonus)` | `lib.rs` | Calculates combo multipliers and speed bonuses for the 3 Arcade mini-games. |
| `rameen_free_string(ptr)` | `lib.rs` | Releases `CString` memory allocated by Rust across the FFI boundary. |

---

## Feature Breakdown

### 1. Home & Daily Drills (`home_tab.dart`, `drill_screen.dart`)
- **Warm Sunset Mountain Climb**: Custom-painted Mt. Fuji sunset trail featuring stepping-stone progress nodes and the user's full-body pixel-art climber avatar.
- **JLPT Level & Chapter Selector**: Switch across **JLPT N5–N1**, launch a 2-minute kana skip test, and pick chapters (`CH 0 Hiragana`, `CH 0 Katakana`, through core vocabulary and grammar chapters).
- **Pre-Drill Briefing & Gojuon Chart**: Interactive daily character tiles with mnemonic tips and a traditional right-to-left Gojuon chart (`a ka sa ta na ha ma ya ra wa n`).
- **Interactive Quiz Engine**: Segmented progress bar, configurable per-question timer, **Ask AI** breakdown sheet, word bookmarking, XP rewards, and automatic Japanese stamp unlocks.

### 2. Library (`library_tab.dart`)
- **My Lists**: Auto-managed *Words learned*, *Words you missed*, and *Bookmarks* lists, plus custom color-coded wordbooks with edit/delete support.
- **For You & Following**: Community wordbook feed with *Like*, *Save*, *Follow*, and *Share* actions.
- **Rust FFI Search & SM-2 Flashcards**: Search seamlessly by Kanji, Kana, Romaji, or meaning, and review any list with flip flashcards backed by the native Rust SM-2 scheduler (*Again / Hard / Good / Easy*).

### 3. Playground (`playground_tab.dart`, `arcade_games.dart`)
- **Rameen Radio**: Japanese audio drama episodes (`#1 新しいへや`, `#2 はじめてのきゅうりょう`, `#3 はなみ`, `#4 スーパーでかいもの`) with synchronized speaker-labeled transcripts, furigana and translation toggles, playback speed (`0.75x–1.5x`), sleep timer, and a persistent **Floating Mini Radio Bar** across tabs.
- **Retro Arcade (`ゲーム`)**: 3 playable CRT-styled mini-games using the `DotGothic16` pixel font:
  1. **Kana Invaders**: Shoot descending kana aliens matching the prompted Romaji.
  2. **Kotoba Dash**: 3-lane Mt. Fuji highway runner—steer your avatar through the Japanese word that fits the prompt.
  3. **Kanji Maze**: Navigate a pixel maze, collect the target Kanji, and dodge the patrolling Oni (`👹`).

### 4. AI Talk (`talk_tab.dart`)
- Structured roleplay scenarios (*Self Introduction*, *Restaurant*, *Shopping*, *Directions*) with defined roles, 3 auto-tracked conversation goals, and daily vocabulary chips.
- Accepts both Japanese and Romaji (automatically normalized by Rust FFI), supports **Feedback Mode ON/OFF**, and optionally connects to **Gemini 2.0 Flash** when an API key is configured in Settings.

### 5. JLPT Mock Test (`mock_test_tab.dart`)
- Supports 3 exam modes: **Start as exam (90 min)**, **Practice without a timer**, and **Mini mock (10 min)**.
- Authentic JLPT question sheets (`言語知識（文字・語彙）`, `文法`, `読解`), furigana toggle (`あ`), exam date goal selector, attempt history, and **Rust `/180` scaled score reports** with section-by-section accuracy bars and answer review.

### 6. Profile, Pixel Avatar Studio & Settings (`profile_tab.dart`, `settings_screen.dart`)
- **Pixel Avatar Studio**: Customize 11 hair styles, 10 hair colors, 4 eye styles, 5 skin tones, 6 outfit colors, plus a *Shuffle* generator synced across the Climb Map, Arcade, and Profile.
- **Japanese Stamp Collection**: 20 collectible stamps across 4 categories (*Japanese Cuisine*, *Wagashi Sweets*, *Tradition*, *Landmarks*).
- **Comprehensive Settings**: Theme switcher (*Warm Washi Light* / *Obsidian Dark* / *System*), interface language toggle (*English* / *Bahasa Indonesia*), furigana toggle, drill timer limits, optional Gemini API key, Home Screen widget preview, and live Rust FFI native diagnostics.

---

## Design System — *Ramen Warm Terracotta*

| Token | Hex | Usage |
| :--- | :--- | :--- |
| `RameenColors.primary` | `#D94826` | Primary Vermilion / Terracotta (headers, CTAs, active accents) |
| `RameenColors.primaryDark` | `#B33618` | Header gradient depth and tactile button shadows |
| `RameenColors.bgLight` | `#FFFBF5` | Warm *Washi Cream* canvas (Light Mode) |
| `RameenColors.bgDark` | `#141210` | Deep *Obsidian* canvas (Dark Mode) |
| `RameenColors.amber` | `#E89B2D` | Golden broth accent, XP badges, bookmarks, Arcade highlights |
| `RameenColors.jade` | `#267D52` | Correct answers, exam pass status, *Words learned* |
| `RameenColors.crimson` | `#C7332A` | `ON AIR` badge, wrong answers, *Words you missed* |

**Typography:** Bundled offline under **SIL Open Font License 1.1**:
- `KleeOne-SemiBold` — clean handwritten-style Japanese script for Kana, Kanji, and drills.
- `DotGothic16-Regular` — crisp pixel display typography for the Arcade games.

---

## Project Structure

```text
Rameen/
├── assets/
│   ├── fonts/                   # DotGothic16 & KleeOne (SIL OFL 1.1)
│   └── icon/rameen_icon.png     # Custom Rameen app icon (1024×1024)
├── docs/
│   └── screenshots/             # Showcase screenshots for README
├── rust/
│   ├── Cargo.toml               # rameen_core crate (cdylib, staticlib, rlib)
│   └── src/
│       ├── lib.rs               # C-ABI FFI exports & unit tests
│       ├── kana.rs              # Kana/Romaji transliteration & fuzzy search
│       ├── srs.rs               # SM-2 Spaced Repetition engine
│       ├── jlpt.rs              # 180-point JLPT scaled exam scorer
│       └── talk.rs              # Offline Japanese conversation evaluator
├── lib/
│   ├── main.dart                # Entry point & MaterialApp root
│   ├── core/rust_bridge.dart    # dart:ffi bindings to librameen_core.so
│   ├── data/curriculum_data.dart# Kana, N5–N1 vocabulary, Radio, Talk, Mock, Stamps
│   ├── models/models.dart       # Immutable domain models
│   ├── state/app_state.dart     # ChangeNotifier + SharedPreferences persistence
│   ├── theme/rameen_theme.dart  # Warm Terracotta Light & Obsidian Dark themes
│   ├── widgets/                 # RameenWordmark, RameenMascotBadge, PixelAvatarWidget, Sheets
│   └── screens/                 # All application screens (Onboarding through Settings)
├── scripts/
│   └── build_rust_android.ps1   # Cross-compiles Rust -> Android jniLibs (.so)
└── test/
    └── widget_test.dart         # Flutter widget tests
```

---

## Build & Run

### Prerequisites
- **Flutter SDK** `3.29+` (Dart `3.7+`)
- **Rust Toolchain** (`rustc`, `cargo`) with Android targets installed:
  ```powershell
  rustup target add aarch64-linux-android x86_64-linux-android
  ```
- **Android SDK & NDK** (`26.3+` / `27.0+`) and **JDK 21** (for Gradle `8.10.2`)

### Steps

1. **Run Rust unit tests and compile Android native libraries (`.so`)**:
   ```powershell
   cd rust
   cargo test
   cd ..
   .\scripts\build_rust_android.ps1
   ```
   This builds and copies `librameen_core.so` into:
   - `android/app/src/main/jniLibs/arm64-v8a/librameen_core.so`
   - `android/app/src/main/jniLibs/x86_64/librameen_core.so`

2. **Install Flutter packages, run static analysis, and run widget tests**:
   ```powershell
   flutter pub get
   flutter analyze
   flutter test
   ```

3. **Build and run on an Android device or emulator**:
   ```powershell
   flutter build apk --debug
   # or launch directly on a connected device/emulator:
   flutter run
   ```

---

## License & Attributions

- Rameen's source code is open for learning and portfolio use.
- Embedded **DotGothic16** and **Klee One** fonts are licensed under the **SIL Open Font License 1.1** (`assets/fonts/dotgothic16-ofl.txt` and `assets/fonts/klee-one-ofl.txt`).
