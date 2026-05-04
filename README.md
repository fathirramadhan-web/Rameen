# 🍜 Rameen — Japanese Language & JLPT Mastery App

**Rameen** is a cross-platform Japanese & JLPT (N5–N1) learning application built with a **Rust native FFI core (`rameen_core`)** and a **Flutter** Warm Terracotta UI.

## Architecture (Rust + Flutter FFI)

```
F:\Rameen
├── rust/                       # Native Rust core crate (cdylib -> librameen_core.so)
│   └── src/
│       ├── lib.rs              # C-ABI FFI exports & unit tests
│       ├── kana.rs             # Hiragana/Katakana ↔ Romaji transliteration & fuzzy search
│       ├── srs.rs              # SM-2 Spaced Repetition scheduler
│       ├── jlpt.rs             # Official 180-point JLPT scaled exam scorer & section analytics
│       └── talk.rs             # Offline Japanese conversation evaluator & roleplay tutor
├── lib/
│   ├── core/rust_bridge.dart   # dart:ffi bindings to librameen_core.so
│   ├── theme/rameen_theme.dart # Ramen Warm Terracotta light & Obsidian dark themes
│   ├── state/app_state.dart    # Persistent user progress, SRS lists, radio & settings
│   ├── data/curriculum_data.dart
│   ├── widgets/                # Custom wordmark, mascot, curved headers, pixel avatar painter
│   └── screens/                # Onboarding, Home Climb Map, Drills, Library, Playground, Talk, Mock Test, Profile, Settings
└── scripts/
    └── build_rust_android.ps1  # Cross-compiles arm64-v8a & x86_64 librameen_core.so via Android NDK
```

## Key Features

- **Home — Warm Sunset Mountain Climb**: Interactive Mt. Fuji climb path with your customizable pixel-art avatar, JLPT N5–N1 selector, chapter picker, streak counter, and stamp progress.
- **Daily Drills & Gojuon Kana Chart**: Pre-drill briefing with tap-to-inspect kana tiles, right-to-left traditional Gojuon chart, timed or untimed quizzes, Ask AI breakdowns, and automatic XP & Japanese stamp rewards.
- **Library (`ことば`)**: Auto-collected *Words learned*, *Words you missed*, *Bookmarks*, custom lists, curated community feeds, **Rust-powered Romaji/Kana fuzzy search**, and an interactive **SM-2 Flashcard engine**.
- **Playground (`遊び場`)**:
  - **Rameen Radio**: Drama episodes with synchronized speaker-labeled Japanese transcripts, furigana & translation toggle, speed control, sleep timer, and a persistent floating mini-player bar.
  - **Retro Arcade (`ゲーム`)**: 3 playable pixel mini-games — *Kana Invaders*, *Kotoba Dash*, and *Kanji Maze* — with Rust combo scoring and automatic missed-word review sync.
- **AI Talk**: Roleplay conversations (*Self Introduction*, *Restaurant*, *Shopping*, *Directions*) with 3 trackable conversation goals, instant **Rust offline Japanese evaluation** (politeness, particles, Romaji auto-conversion), plus optional live Gemini API integration via Settings.
- **JLPT Mock Test**: Timed 90-minute exam mode, untimed practice mode, 10-minute Mini Mock, furigana toggle (`あ`), exam date target tracker, and **Rust 180-point scaled score reports** with section breakdown and answer review.
- **Profile, Pixel Avatar Studio & Settings**: 11 pixel hair styles, colors, eye styles, skin tones, outfits, 20 collectible Japanese stamps, Light/Dark themes, and English / Bahasa Indonesia UI switch.

## Build & Run

1. Run Rust unit tests and compile native Android `.so` libraries:
   ```powershell
   cd rust && cargo test && cd ..
   .\scripts\build_rust_android.ps1
   ```
2. Install Flutter packages and build Android APK:
   ```powershell
   flutter pub get
   flutter build apk --debug
   ```

## Licenses

- Embedded Japanese fonts **DotGothic16** and **Klee One** are licensed under the SIL Open Font License 1.1 (`assets/fonts/`).
