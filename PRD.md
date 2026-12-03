# Product Requirement Document (PRD) - Islamic Accountability App (Rafiq)

## 1. What to Build
Ek mobile application (Flutter) jo do doston (Partners) ko ek sath Islam par amal karne, ibadaat track karne, aur ek dusre ko accountable rakhne mein madad kare. Ye ek "Snapchat Streak" jaisa concept hai lekin Islamic Ibadaat ke liye.

## 2. Targeted User
- 2 Dost (Max 2 users per room).
- Un users ke liye jo namaz, Quran, aur zikr par pabandi chahte hain (university students, so no Ishraq and no Chasht/Duha).

## 3. Core Features
- **Authentication:** Email/Password login. Ek dost invite link bhejega, dusra us se join karega (1 pair = max 2 users).
- **Levels Journey:** 20 Levels ka safar. Har level ka apna naam, color, aur duration (din) hoga. UI mein snake-path (scrollable steps) hoga. Level par tap karne par bottom sheet khulega (My Input, Friend Progress, Calendar).
- **Daily Input:** 5 Namaz (Fajr, Zuhr, Asr, Maghrib, Isha) ke liye 3 options: `On Time`, `Late`, `Missed`.
- **Qaza & Safar Logic:** Safar/Bimari ka mode (`is_travel`). Is mein namaz "Missed" nahi hoti balke "Qaza" banti hai. Ek level mein max **10 Qaza** allowed hain.
- **Streak Reset:** Agar Late Limit cross ho jaye ya 10 se zyada Qaza jama ho jayein (ya koi farz namaz miss ho jaye), to dono doston ka safar **Level 1** se reset ho jayega.
- **Calendar:** Pichli history dekhne ke liye calendar (`table_calendar`, Read-only, previous days not editable).
- **Friend Progress:** Dost ki aaj ki progress dekhne ka read-only option.

## 4. 20-Level Data Structure
| # | Name | Hex Color | Days | Cumulative Focus / Tasks | Late Namaz Limit |
|---:|---|---|---:|---|---:|
| 1 | Aaghaz | `#F5F5F5` | 21 | 5 daily farz namaz on time | 10 |
| 2 | Istiqamat | `#4FC3F7` | 21 | + Tahajjud (5 misses allowed) | 8 |
| 3 | Tilawat | `#81C784` | 30 | + 1 page Quran daily | 8 |
| 4 | Zikr | `#FFD54F` | 30 | + morning/evening azkar and 100 durood | 8 |
| 5 | Taqwa | `#FFB74D` | 30 | + 12 Sunnat-e-Muakkadah | 5 |
| 6 | Sabr | `#A1887F` | 30 | + Surah Mulk and sleep azkar before sleeping | 5 |
| 7 | Shukr | `#F48FB1` | 40 | + 2 pages Quran and 5 min translation | 5 |
| 8 | Ikhlas | `#B39DDB` | 40 | + secret daily sadqa (any amount) | 5 |
| 9 | Tawakkul | `#42A5F5` | 40 | + Monday/Thursday fasts (2 per week) | 5 |
| 10 | Ihsan | `#26A69A` | 45 | + 6 rakat Awwabin after Maghrib, Quran 5 pages | 2 |
| 11 | Khushu | `#B0BEC5` | 45 | + at least 3 prayers in jamaat | 2 |
| 12 | Hilm | `#2E7D32` | 50 | + guard the tongue (no backbiting, lies, abuse), daily self-check | 0 |
| 13 | Ilm | `#3F51B5` | 50 | + 15 min tafseer / hadith / seerat | 0 |
| 14 | Qiyam | `#7E57C2` | 60 | + Tahajjud with max 2 misses | 0 |
| 15 | Hifz | `#8E2B3A` | 60 | + memorize a new ayah daily and revise old | 0 |
| 16 | Jihad-e-Nafs | `#E53935` | 60 | + 3 nafl fasts per week | 0 |
| 17 | Khidmat | `#F4511E` | 75 | + one service or dawah activity together weekly | 0 |
| 18 | Muraqba | `#455A64` | 75 | + 1 para Quran daily, 15 min muraqba and istighfar | 0 |
| 19 | Siddiq | `#FFC107` | 90 | + all 5 prayers in jamaat, Tahajjud, fasts, zero misses | 0 |
| 20 | Firdaus | Gold + White Gradient (`#FFD700` → `#FFFFFF`) | 100 | Everything, 0 late, final level | 0 |
