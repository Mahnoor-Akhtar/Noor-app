import 'package:flutter/material.dart';

/// Metadata for each of the 10 progression levels in Noor.
class LevelDefinition {
  const LevelDefinition({
    required this.level,
    required this.name,
    required this.color,
    required this.days,
    required this.taskSummary,
    required this.quote,
    this.lateLimit = 10,
  });

  final int level;
  final String name;
  final Color color;
  final int days;
  final String taskSummary;
  final String quote;
  final int lateLimit;

  static int lateLimitForLevel(int level) {
    if (level <= 1) return 10;
    if (level <= 4) return 8;
    if (level <= 9) return 5;
    if (level <= 11) return 2;
    return 0;
  }

  static LevelDefinition byLevel(int level) {
    return kGameLevels.firstWhere(
      (l) => l.level == level,
      orElse: () => kGameLevels.first,
    );
  }
}

/// Complete 10-level progression list matching the Noor Level Data List.
const List<LevelDefinition> kGameLevels = [
  LevelDefinition(
    level: 1,
    name: 'Aaghaz (The Beginning)',
    color: Color(0xFFF5F5F5),
    days: 21,
    taskSummary: '5 Daily Prayers on time',
    quote: '“Verily, prayer is enjoined on the believers at fixed hours.”',
  ),
  LevelDefinition(
    level: 2,
    name: 'Istiqamat (Consistency)',
    color: Color(0xFF4FC3F7),
    days: 21,
    taskSummary: '+ Tahajjud (Night Prayer)',
    quote: '“The most beloved deeds to Allah are those done consistently.”',
  ),
  LevelDefinition(
    level: 3,
    name: 'Tilawat (Recitation)',
    color: Color(0xFF81C784),
    days: 30,
    taskSummary: '+ Recite 1 page of Quran daily',
    quote: '“Recitation brings peace to the soul.”',
  ),
  LevelDefinition(
    level: 4,
    name: 'Zikr (Remembrance)',
    color: Color(0xFFFFD54F),
    days: 30,
    taskSummary: '+ Morning/Evening Azkar and 100 Durood',
    quote: '“Verily, in the remembrance of Allah do hearts find rest.”',
  ),
  LevelDefinition(
    level: 5,
    name: 'Taqwa (Piety)',
    color: Color(0xFFFFB74D),
    days: 30,
    taskSummary: '+ 12 Sunnah Muakkadah (Emphasized Sunnah)',
    quote: '“Piety is the key to success.”',
  ),
  LevelDefinition(
    level: 6,
    name: 'Sabr (Patience)',
    color: Color(0xFFA1887F),
    days: 30,
    taskSummary: '+ Surah Mulk and bedtime Azkar before sleeping',
    quote: '“Indeed, Allah is with the patient.”',
  ),
  LevelDefinition(
    level: 7,
    name: 'Shukr (Gratitude)',
    color: Color(0xFFF48FB1),
    days: 40,
    taskSummary: 'Quran Upgrade: 2 pages + 5 mins translation',
    quote: '“If you are grateful, I will surely increase you.”',
  ),
  LevelDefinition(
    level: 8,
    name: 'Ikhlas (Sincerity)',
    color: Color(0xFFB39DDB),
    days: 40,
    taskSummary: '+ Give daily hidden charity (anything)',
    quote: '“Actions are judged only by intentions.”',
  ),
  LevelDefinition(
    level: 9,
    name: 'Tawakkul (Trust)',
    color: Color(0xFF42A5F5),
    days: 40,
    taskSummary: '+ Fast on Mondays and Thursdays',
    quote: '“Whoever relies upon Allah, He is sufficient for him.”',
  ),
  LevelDefinition(
    level: 10,
    name: 'Ihsan (Excellence)',
    color: Color(0xFF26A69A),
    days: 45,
    taskSummary: '+ 6 Rakat Awwabin after Maghrib; Quran Upgrade: 5 pages',
    quote: '“Worship Allah as though you see Him.”',
  ),
];

/// Looks up the [LevelDefinition] for [level] (clamped to 1..10).
LevelDefinition levelDefinitionFor(int level) {
  final idx = (level - 1).clamp(0, kGameLevels.length - 1);
  return kGameLevels[idx];
}
