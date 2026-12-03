# phases.doc.md - Project Breakdown

## Phase 1: Login & Authentication (Foundation)
- [ ] Configure `pubspec.yaml` dependencies (`firebase_core`, `firebase_auth`, `cloud_firestore`, `flutter_riverpod`, `go_router`, `table_calendar`, `google_fonts`, `intl`).
- [ ] Email/Password Sign up & Login screens + `AuthRepository` / Riverpod providers.
- [ ] Invite link / code generation and joining logic (Firestore queries/transactions to link 2 users in `users` collection via `partnerUid`).
- [ ] Configure `go_router` guards (unauthenticated → Login, unpaired → Invite/Join, paired → Level Snake-Path).

**Done when:** Two users can sign up with Email/Password, User A generates an invite link/code, User B joins to pair both (`partnerUid` linked), and a 3rd user cannot join an already-paired user.

---

## Phase 2: Dashboard & Level UI (Design)
- [ ] Dark Purple/White Glittery Theme Setup (`#1A0B2E` background, `#3F1D5A` glassmorphic cards, Poppins/Montserrat fonts).
- [ ] Encode 20-level `level_data.dart` in `lib/core/constants/`.
- [ ] Snake-path Level Screen (Scrollable list with custom glowing circular `LevelNode` widgets using level colors + `BoxShadow` glow).
- [ ] Bottom sheet on tapping a level (with actions: `My Input`, `Friend Progress`, `Calendar`).

**Done when:** Paired users see the Dark Purple glassmorphism snake-path with all 20 levels, glowing active node, and tapping a level opens the 3-option bottom sheet.

---

## Phase 3: CRUD & Core Logic (The Engine)
- [ ] Daily Input Screen (5 Namaz buttons via `NamazRow`: `On Time`, `Late`, `Missed`, preventing double submission).
- [ ] Safar/Bimari Toggle (`SafarToggle`: switches `Missed` to `Qaza`, sets `is_travel: true`).
- [ ] Qaza Tracker UI (Max 10 limit per level, tracked via `pending_qaza_count`).
- [ ] Streak Calculation Logic (`StreakLogicService`: check late limits per level & max 10 qaza limit; reset both friends to Level 1 when exceeded; auto-lock past days at 12:00 AM via timer/stream).

**Done when:** Logging today's 5 namaz persists to `daily_logs/{uid}_{YYYY-MM-DD}`, Safar mode converts Missed → Qaza, exceeding late or 10-Qaza limit resets both partners to Level 1, and past days cannot be edited.

---

## Phase 4: Additional Features
- [ ] Friend Progress Screen (Read-only view of friend's today status from `daily_logs/{partnerUid}_{YYYY-MM-DD}`).
- [ ] History Calendar (`table_calendar` read-only view showing past days' statuses).
- [ ] Daily Notifications for Namaz times (optional for MVP).

**Done when:** User can inspect partner's live today status (read-only) and browse previous days on the read-only History Calendar.

---

## Phase 5: Testing & Quality Assurance
- [ ] Test Streak break logic (late limit cross & >10 Qaza limit cross).
- [ ] Test Safar mode Qaza logic (`is_travel` converting Missed to Qaza).
- [ ] Ensure date locking works at 12:00 AM (midnight rollover timer/stream + read-only enforcement).

**Done when:** All unit/widget tests pass and manual QA verifies streak reset, Safar Qaza rules, and midnight date locking on two devices.

---

## Phase 6: Deployment
- [ ] Build APK/App Bundle (`flutter build apk` / `flutter build appbundle`).
- [ ] Setup and deploy Firebase Firestore security rules (`firestore.rules`).

**Done when:** Release build succeeds cleanly and Firestore rules enforce pair-only read/write access and locked past-day rules.
