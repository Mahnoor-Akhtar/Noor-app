> **Read this file first in every session and update it at the end.**

# Rafiq — Project Memory (`memory.md`)

## Purpose
This file is the persistent cross-session working memory for **Rafiq** (Islamic Accountability App). It keeps architectural decisions aligned across coding sessions and ensures every session starts with exact knowledge of what is done and what comes next.

---

## Memory (Project Summary & Locked Decisions)
- **App:** Islamic Accountability App ("Rafiq") — 2 friends (`Max 2 users per room`), Snapchat-streak style accountability for ibadaat.
- **UI & Theme:** Dark Purple Glassmorphism (`#1A0B2E` background, `#3F1D5A` cards, `#FFFFFF` text, `Poppins`/`Montserrat` via `google_fonts`), Neon Green (`#00E676`), Yellow/Orange (`#FFD54F`), Neon Red (`#FF5252`), 20-level scrollable **snake-path** with glowing `LevelNode` circles and bottom sheet (`My Input`, `Friend Progress`, `Calendar`).
- **Rules & Mechanics:**
  - Strict 20-level data structure (`Aaghaz` → `Firdaus`), university student focus (no Ishraq, no Chasht/Duha).
  - 5 Namaz daily input: `On Time`, `Late`, `Missed` (+ `Safar / Bimari` toggle converting `Missed` → `Qaza`, max **10 Qaza** allowed per level).
  - Exceeding the level's late limit or >10 Qaza (or missing namaz outside Safar mode) resets **both** friends to Level 1.
  - Past days lock automatically at `12:00 AM` (read-only `table_calendar` history).
- **Tech Stack & Libraries:**
  - Flutter (Dart 3.13.4 / Flutter 3.47.5), `flutter_riverpod`, `go_router`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `table_calendar`, `google_fonts`, `intl`.
  - No heavy local SQLite; no complex image assets (use built-in icons & gradients).
- **Firestore Schema:**
  - `users/{uid}`: `uid`, `email`, `partnerUid`, `currentLevel`, `levelStartDate`.
  - `daily_logs/{uid}_{YYYY-MM-DD}`: `date`, `fajr`, `zuhr`, `asr`, `maghrib`, `isha`, `is_travel`, `pending_qaza_count`.
- **Source-of-Truth Docs:** `PRD.md`, `rules.md`, `phases.doc.md`, `design.md`, `architecture.md`.

---

## What Happened (Chronological Log)
- **Session 0 (2026-12-02):** Created the 6 project documentation files.
- **Session 1 (2026-12-02):**
  - Ran `flutter create --project-name rafiq --org com.rafiq.app --no-pub .` in `c:\flutter\Streak` (Flutter 3.47.5, Dart 3.13.4 — wrote 131 starter files).
  - Updated `PRD.md`, `rules.md`, `phases.doc.md`, `design.md`, `architecture.md`, and `memory.md` to match the user's Dark Purple Glassmorphism snake-path + Safar/Qaza specification and Firestore schema while keeping the 20-level data structure.
  - Built the complete interactive image-overlay frontend UI (no Firebase yet): updated `pubspec.yaml` (`assets/images/`, `google_fonts`), created `lib/widgets/image_screen_shell.dart`, updated `lib/main.dart`, and implemented all 8 screens (`SplashScreen` with 4s zoom, pulsing center glow, `GoogleFonts.poppins` bottom text `"Rafiq"` + `"Sath Chalein, Ibadat Ke Safar Mein"`, plus `SignUpScreen`, `LoginScreen`, `LevelsScreen`, `DailyPrayerScreen`, `FriendProgressScreen`, `CalendarScreen`, `InvitePartnerScreen`) + `test/widget_test.dart`.

---

## Currently Working
- **Current Phase:** Frontend UI Prototype — *Complete (awaiting user's `assets/images/*.png` files and coordinate fine-tuning if needed)*
- **Current File:** `lib/main.dart` and `lib/screens/*`
- **Next Step:** User adds the 9 PNG files (`splash.png`, `signup.png`, `signin.png`, `partner_code.png`, `levels.png`, `daily_prayer.png`, `progress.png`, `calendar.png`, `logo.png`) to `assets/images/`, verifies overlay alignment on device/emulator, and then proceeds to Firebase integration (Phase 1+ in `phases.doc.md`).

---

## Updates (How & When to Update This File)
1. **Before coding:** Read `memory.md` and check the active phase in `phases.doc.md`.
2. **At session end (mandatory):** Update **What Happened**, **Currently Working**, and check off verified items in `phases.doc.md`.
