<p align="center">
  <img src="assets/icon/rameen_icon.png" width="96" height="96" alt="Rameen App Icon" />
</p>

<h1 align="center">Rameen</h1>

<p align="center">
  <strong>Aplikasi Pembelajaran Bahasa Jepang &amp; Persiapan JLPT (N5–N1) berbasis Rust Native FFI + Flutter</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Rust-FFI%20Core-D94826?style=flat-square&logo=rust&logoColor=white" alt="Rust FFI Core" />
  <img src="https://img.shields.io/badge/Flutter-3.29%2B-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android%20(arm64%20%7C%20x86__64)-267D52?style=flat-square&logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/JLPT-N5%20%E2%80%93%20N1-E89B2D?style=flat-square" alt="JLPT N5-N1" />
</p>

---

## Tentang Projek

**Rameen** adalah aplikasi belajar bahasa Jepang dan persiapan ujian **JLPT (N5 sampai N1)** yang dirancang **offline-first** dengan memisahkan **antarmuka modern Flutter** (tema kustom *Ramen Warm Terracotta*) dan **mesin komputasi inti dalam Rust (`rameen_core`)** melalui `dart:ffi`.

Seluruh logika pemrosesan bahasa Jepang—mulai dari transliterasi Hiragana/Katakana ↔ Romaji, fuzzy search kosakata, penjadwal *Spaced Repetition* **SM-2**, penilaian skala resmi JLPT `/180`, hingga evaluator percakapan Jepang offline—berjalan secara native di library `librameen_core.so` tanpa bergantung pada server eksternal.

---

## Galeri Tampilan Aplikasi

<p align="center">
  <table>
    <tr>
      <td align="center">
        <img src="docs/screenshots/onboarding.png" width="210" alt="Onboarding Rameen" /><br />
        <sub><b>Onboarding &amp; Goal Picker</b></sub>
      </td>
      <td align="center">
        <img src="docs/screenshots/home.png" width="210" alt="Home Climb Map" /><br />
        <sub><b>Home — Sunset Mountain Climb</b></sub>
      </td>
      <td align="center">
        <img src="docs/screenshots/library.png" width="210" alt="Library Wordbook" /><br />
        <sub><b>Library (ことば) &amp; Wordbooks</b></sub>
      </td>
    </tr>
    <tr>
      <td align="center">
        <img src="docs/screenshots/playground.png" width="210" alt="Playground Radio & Arcade" /><br />
        <sub><b>Playground — Radio &amp; Arcade</b></sub>
      </td>
      <td align="center">
        <img src="docs/screenshots/talk.png" width="210" alt="AI Talk Roleplay" /><br />
        <sub><b>AI Talk Roleplay Tutor</b></sub>
      </td>
      <td align="center">
        <img src="docs/screenshots/mock_test.png" width="210" alt="JLPT Mock Test" /><br />
        <sub><b>JLPT Mock Test Suite</b></sub>
      </td>
    </tr>
    <tr>
      <td align="center" colspan="3">
        <img src="docs/screenshots/profile.png" width="210" alt="Profile & Pixel Avatar" /><br />
        <sub><b>Profile, Pixel Avatar Studio &amp; Stamp Collection</b></sub>
      </td>
    </tr>
  </table>
</p>

---

## Alur Aplikasi (User Flow)

```mermaid
flowchart TD
    Start([Buka Aplikasi Rameen]) --> CheckOnboard{Sudah Onboarding?}
    CheckOnboard -- Belum --> Onboard[Onboarding: Pilih Tujuan Belajar]
    Onboard --> Auth[Auth Sheet / Daftar & Masuk Lokal]
    Auth --> Shell[Main Shell - 6 Tab Utama]
    CheckOnboard -- Sudah --> Shell

    Shell --> T1[Home: Peta Pendakian Gunung Fuji]
    Shell --> T2[Library: Pustaka Kosakata & Komunitas]
    Shell --> T3[Playground: Rameen Radio & 3 Game Arkade]
    Shell --> T4[Talk: Simulasi Percakapan AI]
    Shell --> T5[Mock Test: Ujian Simulasi JLPT]
    Shell --> T6[Profile: Avatar Piksel, Post, Stempel & Settings]

    T1 --> LevelChap[Pilih Level N5–N1 & Bab]
    T1 --> DrillBrief[Briefing Latihan & Tabel Gojuon Kanan-ke-Kiri]
    DrillBrief --> DrillQuiz[Kuis Interaktif + Ask AI + XP]
    DrillQuiz --> SyncProgress[(Sinkronisasi XP, Streak, Kata Dikuasai/Terlewat & Stempel)]

    T2 --> Search[Rust FFI Fuzzy Search: Kanji / Kana / Romaji]
    T2 --> Flashcard[Flashcard SM-2 Native Rust]
    Flashcard --> SyncProgress

    T3 --> Radio[Rameen Radio Player + Transkrip Sinkron + Floating Mini Bar]
    T3 --> Arcade[Kana Invaders / Kotoba Dash / Kanji Maze]
    Arcade --> SyncProgress

    T4 --> TalkChat[Chat Roleplay + 3 Target Percakapan]
    TalkChat --> EvalEngine{Gemini API Key?}
    EvalEngine -- Tidak Ada --> RustTalk[Evaluator Offline Rust FFI]
    EvalEngine -- Ada --> CloudTalk[Gemini 2.0 Flash + Skor Rust FFI]

    T5 --> ExamRun[Exam 90m / Practice / Mini Mock 10m]
    ExamRun --> RustGrade[Penilaian Skala Resmi 180 di Rust FFI]
    RustGrade --> Report[Laporan Nilai, Analitik Bagian & Review Jawaban]
```

---

## Arsitektur Sistem (Rust + Flutter FFI)

Rameen menerapkan arsitektur berlapis (*layered architecture*) di mana Flutter bertanggung jawab atas rendering UI, navigasi, animasi, dan state lokal, sementara Rust menangani komputasi bahasa & penilaian secara native melalui **C-ABI FFI**.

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
    UI -. "Opsional (jika API Key diisi)" .-> Gemini
```

### Kontrak FFI Native (`librameen_core.so`)

Seluruh string yang dialokasikan oleh Rust dikembalikan sebagai `*mut c_char` dan dibebaskan secara aman dari sisi Dart melalui `rameen_free_string`.

| Simbol C-ABI | Modul Rust | Fungsi |
| :--- | :--- | :--- |
| `rameen_core_version()` | `lib.rs` | Mengembalikan versi engine native (`rameen-core 1.0.0 (Rust FFI)`). |
| `rameen_kana_to_romaji(ptr)` | `kana.rs` | Mengonversi Hiragana/Katakana (termasuk yōon, sokuon `っ`, dan vokal panjang `ー`) ke Romaji. |
| `rameen_romaji_to_hiragana(ptr)` | `kana.rs` | Mengonversi input Romaji ke Hiragana secara real-time untuk chat & pencarian. |
| `rameen_matches_query(q, jp, rd, mn)` | `kana.rs` | Pencarian lintas aksara (Kanji, Kana, Romaji, dan arti EN/ID) untuk Library. |
| `rameen_sm2_review_json(json)` | `srs.rs` | Menghitung interval review berikutnya, *ease factor*, dan persentase *mastery* algoritma SM-2. |
| `rameen_score_mock_exam_json(json)` | `jlpt.rs` | Menghitung skor skala `/180`, status lulus sesuai ambang N5–N1, grade, pace, & saran belajar. |
| `rameen_evaluate_talk_turn_json(json)` | `talk.rs` | Mengevaluasi kalimat bahasa Jepang pengguna (bentuk sopan `です/ます`, partikel, skor akurasi/tata bahasa/naturalness) dan menghasilkan balasan tutor offline. |
| `rameen_arcade_calc_points(base, combo, bonus)` | `lib.rs` | Kalkulasi skor kombo dan bonus kecepatan untuk 3 game Arkade. |
| `rameen_free_string(ptr)` | `lib.rs` | Membebaskan memori `CString` hasil alokasi FFI. |

---

## Rincian Fitur per Modul

### 1. Home & Daily Drill (`home_tab.dart`, `drill_screen.dart`)
- **Warm Sunset Mountain Climb**: Peta pendakian Gunung Fuji bertema senja yang digambar dengan `CustomPainter`, lengkap dengan jalur berliku, node langkah, serta avatar piksel full-body pengguna.
- **Level & Chapter Selector**: Berpindah bebas antar level **JLPT N5–N1** beserta tes lompat kana (*2-minute skip test*) dan pemilih bab (`CH 0 Hiragana`, `CH 0 Katakana`, hingga bab kosakata & tata bahasa).
- **Briefing & Tabel Gojuon**: Kartu pratinjau huruf harian yang bisa diketuk, tips mnemonik, dan tabel Gojuon tradisional kanan-ke-kiri (`a ka sa ta na ha ma ya ra wa n`).
- **Mesin Latihan Interaktif**: Progres bar tersegmentasi, opsi batas waktu per soal, panel **Ask AI**, bookmark bintang, hadiah XP, dan pembukaan stempel Jepang otomatis.

### 2. Library / Pustaka (`library_tab.dart`)
- **My Lists**: Koleksi otomatis *Words learned*, *Words you missed*, *Bookmarks*, plus pembuatan daftar kustom dengan pilihan warna dan mode edit/hapus.
- **For You & Following**: Feed daftar kosakata komunitas dengan fitur *Like*, *Save*, *Follow*, dan *Share*.
- **Rust FFI Search & SM-2 Flashcards**: Pencarian kata memakai Romaji/Kana/Kanji/arti, serta mode kartu flip interaktif dengan rating *Again / Hard / Good / Easy* berbasis Rust SM-2.

### 3. Playground (`playground_tab.dart`, `arcade_games.dart`)
- **Rameen Radio**: Drama audio belajar bahasa Jepang (`#1 新しいへや`, `#2 はじめてのきゅうりょう`, `#3 はなみ`, `#4 スーパーでかいもの`) dengan transkrip sinkron per pembicara, toggle furigana & terjemahan, kontrol kecepatan (`0.75x–1.5x`), sleep timer, serta **Floating Mini Radio Bar** yang tetap tampil saat berpindah tab.
- **Arcade (`ゲーム`)**: 3 mini-game bergaya retro CRT (font `DotGothic16`):
  1. **Kana Invaders**: Tembak alien kana sesuai romaji target.
  2. **Kotoba Dash**: Pelari 3 jalur di jalan Gunung Fuji—arahkan avatar ke kata Jepang yang tepat.
  3. **Kanji Maze**: Jelajahi labirin piksel, ambil Kanji target, dan hindari patroli Oni (`👹`).

### 4. AI Talk (`talk_tab.dart`)
- Skenario roleplay (*Self Introduction*, *Restaurant*, *Shopping*, *Directions*) lengkap dengan peran pengguna, peran tutor, 3 target percakapan yang tercentang otomatis, serta chip kata hari ini.
- Input mendukung bahasa Jepang langsung maupun Romaji (otomatis dikonversi oleh Rust FFI), dengan **Feedback Mode ON/OFF** serta dukungan opsional **Gemini 2.0 Flash API Key** di Settings.

### 5. JLPT Mock Test (`mock_test_tab.dart`)
- Tersedia 3 mode: **Start as exam (90 min)**, **Practice without a timer**, dan **Mini mock (10 min)**.
- Antarmuka lembar soal JLPT autentik (`言語知識（文字・語彙）`, `文法`, `読解`), toggle furigana (`あ`), pelacak target tanggal ujian JLPT, riwayat ujian, serta laporan skor skala 180 dari Rust.

### 6. Profile, Pixel Avatar Studio & Settings (`profile_tab.dart`, `settings_screen.dart`)
- **Pixel Avatar Studio**: 11 gaya rambut, 10 warna rambut, 4 gaya mata, 5 warna kulit, 6 warna pakaian, dan tombol *Shuffle* yang langsung ter-render di seluruh aplikasi.
- **Koleksi Stempel Jepang**: 20 stempel dalam 4 kategori (*Japanese Cuisine*, *Wagashi Sweets*, *Tradition*, *Landmarks*).
- **Settings Lengkap**: Ganti tema (*Warm Washi Light* / *Obsidian Dark* / *System*), ganti bahasa antarmuka (*English* / *Bahasa Indonesia*), pengaturan furigana, batas waktu latihan, Gemini API key, pratinjau Home Screen Widget, serta diagnostik status native Rust FFI.

---

## Sistem Desain — *Ramen Warm Terracotta*

| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `RameenColors.primary` | `#D94826` | Vermilion / Terracotta utama (header, tombol CTA, aksen aktif) |
| `RameenColors.primaryDark` | `#B33618` | Gradasi header & bayangan tombol |
| `RameenColors.bgLight` | `#FFFBF5` | Latar belakang *Washi Cream* hangat (Light Mode) |
| `RameenColors.bgDark` | `#141210` | Latar belakang *Obsidian* (Dark Mode) |
| `RameenColors.amber` | `#E89B2D` | Aksen kaldu emas, XP, bookmark, & sorotan Arkade |
| `RameenColors.jade` | `#267D52` | Status benar, kelulusan ujian, & *Words learned* |
| `RameenColors.crimson` | `#C7332A` | Badge `ON AIR`, jawaban salah, & *Words you missed* |

**Tipografi:** Menggunakan font terbuka berlisensi **SIL OFL 1.1** yang dibundel offline:
- `KleeOne-SemiBold` — aksara Jepang (Hiragana, Katakana, Kanji) agar mudah dibaca layaknya tulisan tangan rapi.
- `DotGothic16-Regular` — tampilan piksel retro untuk 3 game Arkade.

---

## Struktur Direktori

```text
Rameen/
├── assets/
│   ├── fonts/                   # DotGothic16 & KleeOne (SIL OFL 1.1)
│   └── icon/rameen_icon.png     # Ikon aplikasi kustom Rameen (1024×1024)
├── docs/
│   └── screenshots/             # Screenshot tampilan aplikasi Rameen untuk README
├── rust/
│   ├── Cargo.toml               # Crate rameen_core (cdylib, staticlib, rlib)
│   └── src/
│       ├── lib.rs               # FFI C-ABI exports + unit tests
│       ├── kana.rs              # Transliterasi Kana/Romaji & fuzzy search
│       ├── srs.rs               # Penjadwal SM-2 Spaced Repetition
│       ├── jlpt.rs              # Mesin penilaian skala 180 JLPT
│       └── talk.rs              # Evaluator percakapan Jepang offline
├── lib/
│   ├── main.dart                # Entry point & MaterialApp root
│   ├── core/rust_bridge.dart    # Binding dart:ffi ke librameen_core.so
│   ├── data/curriculum_data.dart# Dataset Kana, kosakata N5–N1, Radio, Talk, Mock, Stempel
│   ├── models/models.dart       # Model data domain
│   ├── state/app_state.dart     # ChangeNotifier + persistensi SharedPreferences
│   ├── theme/rameen_theme.dart  # Tema Warm Terracotta Light & Obsidian Dark
│   ├── widgets/                 # RameenWordmark, RameenMascotBadge, PixelAvatarWidget, Sheets
│   └── screens/                 # Seluruh layar aplikasi (Onboarding hingga Settings)
├── scripts/
│   └── build_rust_android.ps1   # Script cross-compile Rust -> Android jniLibs (.so)
└── test/
    └── widget_test.dart         # Pengujian widget Flutter
```

---

## Panduan Build & Menjalankan

### Prasyarat
- **Flutter SDK** `3.29+` (Dart `3.7+`)
- **Rust Toolchain** (`rustc`, `cargo`) dengan target Android terpasang:
  ```powershell
  rustup target add aarch64-linux-android x86_64-linux-android
  ```
- **Android SDK & NDK** (`26.3+` / `27.0+`) serta **JDK 21** (untuk Gradle `8.10.2`)

### Langkah Build

1. **Jalankan unit test Rust & kompilasi library native Android (`.so`)**:
   ```powershell
   cd rust
   cargo test
   cd ..
   .\scripts\build_rust_android.ps1
   ```
   Script ini akan menghasilkan `librameen_core.so` ke:
   - `android/app/src/main/jniLibs/arm64-v8a/librameen_core.so`
   - `android/app/src/main/jniLibs/x86_64/librameen_core.so`

2. **Unduh dependensi Flutter, jalankan static analysis & test**:
   ```powershell
   flutter pub get
   flutter analyze
   flutter test
   ```

3. **Build & jalankan di perangkat / emulator Android**:
   ```powershell
   flutter build apk --debug
   # atau jalankan langsung ke perangkat/emulator terhubung:
   flutter run
   ```

---

## Lisensi & Atribusi

- Kode sumber aplikasi Rameen bersifat terbuka untuk pembelajaran dan pengembangan portofolio.
- Font **DotGothic16** dan **Klee One** dilisensikan di bawah **SIL Open Font License 1.1** (lihat `assets/fonts/dotgothic16-ofl.txt` dan `assets/fonts/klee-one-ofl.txt`).
