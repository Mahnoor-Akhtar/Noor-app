# rules.md - Project Rules & Guidelines

## 0. Session Workflow
- Always read `memory.md` first before inspecting or editing code.
- Work on one phase at a time as listed in `phases.doc.md`, and update `memory.md` at the end of every session.

## 1. What to Use
- **Framework:** Flutter (Dart)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Backend:** Firebase (Firestore, Auth, Cloud Functions if needed)
- **Navigation:** GoRouter (`go_router`)
- **Date Handling:** `intl` package

## 2. What to Avoid
- No heavy local SQLite databases (Firebase Firestore is enough).
- Do not allow editing of past days (Previous day inputs are locked).
- Do not use complex image assets for UI; use Flutter's built-in icons and gradients to keep the app size small.
- No Ishraq and no Chasht/Duha prayers.

## 3. Libraries & Dependencies
- `firebase_core`, `firebase_auth`, `cloud_firestore`
- `flutter_riverpod` (for state)
- `go_router` (for navigation)
- `table_calendar` (for History Calendar)
- `google_fonts` (for Typography)
- `intl` (for Date Handling)

## 4. Error Handling
- Show user-friendly Snackbars for errors (e.g., "Network Error").
- Prevent double submission of daily tasks.
- Handle midnight date change automatically using a timer/stream.

## 5. Boundaries of AI
- AI must strictly follow the 20-level data structure provided in `PRD.md`.
- Do not add extra features not mentioned in the PRD.
- Do not add extra packages outside Section 3 without asking first.
- Never commit secrets or API keys directly in source code if restricted.
