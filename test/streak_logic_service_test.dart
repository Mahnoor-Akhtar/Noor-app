import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/streak_logic_service.dart';

Map<String, dynamic> _perfectDay({
  bool tahajjud = true,
  bool quran = true,
  bool darood = true,
  bool bedtime = true,
  bool charity = true,
  bool fast = true,
  bool awwabin = true,
}) {
  return {
    'fajr': 'on_time',
    'zuhr': 'on_time',
    'asr': 'on_time',
    'maghrib': 'on_time',
    'isha': 'on_time',
    'is_travel': false,
    'tahajjud': tahajjud,
    'quran': quran,
    'darood': darood,
    'bedtime': bedtime,
    'charity': charity,
    'fast': fast,
    'awwabin': awwabin,
  };
}

void main() {
  test('Level 1 breaks if farz prayer is missed outside Safar Mode', () {
    final res = StreakLogicService.evaluateLogsForLevel(
      level: 1,
      completedDayLogs: [
        _perfectDay(),
        {
          ..._perfectDay(),
          'asr': 'missed',
          'is_travel': false,
        },
      ],
    );
    expect(res.shouldBreak, isTrue);
  });

  test('Level 1 allows up to 10 late prayers and breaks on 11th', () {
    final dayWith5Late = {
      'fajr': 'late',
      'zuhr': 'late',
      'asr': 'late',
      'maghrib': 'late',
      'isha': 'late',
      'is_travel': false,
    };

    final ok = StreakLogicService.evaluateLogsForLevel(
      level: 1,
      completedDayLogs: [dayWith5Late, dayWith5Late],
    );
    expect(ok.shouldBreak, isFalse);
    expect(ok.lateUsed, 10);

    final broken = StreakLogicService.evaluateLogsForLevel(
      level: 1,
      completedDayLogs: [
        dayWith5Late,
        dayWith5Late,
        {..._perfectDay(), 'fajr': 'late'},
      ],
    );
    expect(broken.shouldBreak, isTrue);
  });

  test('Level 2 allows 5 Tahajjud misses and breaks on 6th', () {
    final ok = StreakLogicService.evaluateLogsForLevel(
      level: 2,
      completedDayLogs: List.generate(5, (_) => _perfectDay(tahajjud: false)),
    );
    expect(ok.shouldBreak, isFalse);

    final broken = StreakLogicService.evaluateLogsForLevel(
      level: 2,
      completedDayLogs: List.generate(6, (_) => _perfectDay(tahajjud: false)),
    );
    expect(broken.shouldBreak, isTrue);
  });

  test('Level 3 requires Quran daily (0 misses allowed)', () {
    final broken = StreakLogicService.evaluateLogsForLevel(
      level: 3,
      completedDayLogs: [_perfectDay(quran: false)],
    );
    expect(broken.shouldBreak, isTrue);
  });

  test('Level 4 allows 5 Durood/Azkar misses and breaks on 6th', () {
    final ok = StreakLogicService.evaluateLogsForLevel(
      level: 4,
      completedDayLogs: List.generate(5, (_) => _perfectDay(darood: false)),
    );
    expect(ok.shouldBreak, isFalse);

    final broken = StreakLogicService.evaluateLogsForLevel(
      level: 4,
      completedDayLogs: List.generate(6, (_) => _perfectDay(darood: false)),
    );
    expect(broken.shouldBreak, isTrue);
  });

  test('Level 9 allows 2 Roza misses and breaks on 3rd', () {
    final ok = StreakLogicService.evaluateLogsForLevel(
      level: 9,
      completedDayLogs: List.generate(2, (_) => _perfectDay(fast: false)),
    );
    expect(ok.shouldBreak, isFalse);

    final broken = StreakLogicService.evaluateLogsForLevel(
      level: 9,
      completedDayLogs: List.generate(3, (_) => _perfectDay(fast: false)),
    );
    expect(broken.shouldBreak, isTrue);
  });
}
