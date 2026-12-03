# design.md - UI/UX Guidelines

## 1. UI/UX Principles
- Clean, Glassmorphism (frosted glass) aesthetic using subtle translucent surfaces, thin white borders (`Colors.white.withOpacity(0.15)`), and `BackdropFilter` where appropriate.
- Minimalistic input (No typing needed, just taps).
- Clear feedback (Glowing effects for current level).
- Keep app size small: use Flutter's built-in icons and gradients rather than complex image assets.

## 2. Color & Theme
- **Primary:** Dark Purple (`#1A0B2E` background, `#3F1D5A` cards).
- **Secondary:** White (`#FFFFFF`) for text.
- **Accent Colors (Tasks):**
  - On Time: Neon Green (`#00E676`)
  - Late: Yellow/Orange (`#FFD54F`)
  - Missed/Qaza: Neon Red (`#FF5252`)
- **Glitter/Glow:** Use `BoxShadow` with high blur radius (`blurRadius: 20–28`, `spreadRadius: 2–4`) for the active level node.

### 20 Level Colors (for Snake-Path `LevelNode`s)
- L1 Aaghaz (`#F5F5F5`), L2 Istiqamat (`#4FC3F7`), L3 Tilawat (`#81C784`), L4 Zikr (`#FFD54F`), L5 Taqwa (`#FFB74D`), L6 Sabr (`#A1887F`), L7 Shukr (`#F48FB1`), L8 Ikhlas (`#B39DDB`), L9 Tawakkul (`#42A5F5`), L10 Ihsan (`#26A69A`), L11 Khushu (`#B0BEC5`), L12 Hilm (`#2E7D32`), L13 Ilm (`#3F51B5`), L14 Qiyam (`#7E57C2`), L15 Hifz (`#8E2B3A`), L16 Jihad-e-Nafs (`#E53935`), L17 Khidmat (`#F4511E`), L18 Muraqba (`#455A64`), L19 Siddiq (`#FFC107`), L20 Firdaus (`LinearGradient` `#FFD700` → `#FFFFFF`).

## 3. Fonts & Typography
- **Font Family:** `Poppins` or `Montserrat` (via `google_fonts`).
- **Headings:** Bold, `22sp`–`26sp`, `#FFFFFF`.
- **Body:** Regular, `14sp`–`16sp`, `#FFFFFF` / `#E0D7EC`.

## 4. Core UI Components
- `LevelNode`: Circle with gradient (using the level's color), level number/name, and glowing `BoxShadow` for the active node.
- `NamazRow`: Text (`Fajr`, `Zuhr`, `Asr`, `Maghrib`, `Isha`) + 3 Toggle Buttons (`On Time`, `Late`, `Missed` — or `Qaza` when `SafarToggle` is active).
- `SafarToggle`: A switch/radio button at the top of the Daily Input screen (`Safar / Bimari Mode`).
- `LevelBottomSheet`: Modal sheet on tapping a `LevelNode` with 3 entries: `My Input`, `Friend Progress`, and `Calendar`.
