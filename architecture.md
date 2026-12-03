# architecture.md - App Architecture & Folder Structure

## 1. Architecture
- **Pattern:** Feature-First Architecture (Clean Architecture inspired).
- **State Management:** Riverpod (`flutter_riverpod`).
- **Navigation:** `go_router`.

## 2. Tech Stack
- Flutter (Frontend)
- Firebase Auth (Email/Password)
- Cloud Firestore (Database)

## 3. Folder & File Structure

```text
lib/
 ├── core/
 │   ├── constants/        # colors.dart, strings.dart, level_data.dart
 │   ├── theme/            # dark_purple_theme.dart
 │   └── utils/            # date_helpers.dart
 ├── features/
 │   ├── auth/             # login, signup, invite
 │   ├── levels/           # level_screen, snake_path_widget
 │   ├── daily_log/        # input_screen, qaza_tracker, calendar_screen
 │   └── friend/           # friend_progress_screen
 ├── models/
 │   ├── user_model.dart
 │   └── daily_log_model.dart
 ├── services/
 │   ├── firebase_service.dart
 │   └── streak_logic_service.dart
 └── main.dart
```

## 4. Database Schema (Firestore)

### Collection: `users`
- Document ID: `{uid}`
- `uid` (`String`)
- `email` (`String`)
- `partnerUid` (`String?`, `null` initially)
- `currentLevel` (`int`, default: `1`)
- `levelStartDate` (`Timestamp`)

### Collection: `daily_logs`
- Document ID: `{uid}_{YYYY-MM-DD}`
- `date` (`String`, `YYYY-MM-DD`)
- `fajr` (`String`: `'on_time' | 'late' | 'missed' | 'qaza'`)
- `zuhr` (`String`: `'on_time' | 'late' | 'missed' | 'qaza'`)
- `asr` (`String`: `'on_time' | 'late' | 'missed' | 'qaza'`)
- `maghrib` (`String`: `'on_time' | 'late' | 'missed' | 'qaza'`)
- `isha` (`String`: `'on_time' | 'late' | 'missed' | 'qaza'`)
- `is_travel` (`bool`)
- `pending_qaza_count` (`int`)

## 5. Streak, Midnight Lock & Pair Rules
- **Pair Link:** Only 2 users can be linked (`userA.partnerUid == userB.uid` and `userB.partnerUid == userA.uid`).
- **Midnight Lock:** A timer/stream tracks local midnight (`12:00 AM`) via `date_helpers.dart`. Once a date passes, previous `daily_logs` documents are read-only (`Calendar` view only).
- **Streak & Reset Evaluation (`StreakLogicService`):**
  - Checks total `late` prayers against the current level's late limit (`level_data.dart`: L1: 10, L2–4: 8, L5–9: 5, L10–11: 2, L12–20: 0).
  - Checks `pending_qaza_count` against the max **10 Qaza** per level limit.
  - If either partner misses a prayer (when `is_travel == false`), exceeds the late limit, or exceeds 10 Qaza, both partners' `currentLevel` resets to `1` and `levelStartDate` updates inside a Firestore transaction/batch.
