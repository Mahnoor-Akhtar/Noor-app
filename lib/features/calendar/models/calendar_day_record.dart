/// Daily completion status shown as glowing circular rings on the Calendar.
enum CalendarDayStatus {
  perfect,
  late,
  missed,
  empty,
}

/// Single bullet line rendered inside the Calendar Day Summary card.
class CalendarSummaryLine {
  const CalendarSummaryLine({
    required this.text,
    this.isCompleted = true,
    this.isWarning = false,
    this.isMissed = false,
  });

  final String text;
  final bool isCompleted;
  final bool isWarning;
  final bool isMissed;
}

/// Summary details displayed in the Day Summary card for a selected date.
class CalendarDaySummary {
  const CalendarDaySummary({
    required this.status,
    required this.level,
    required this.lines,
    required this.encouragement,
  });

  factory CalendarDaySummary.empty() {
    return const CalendarDaySummary(
      status: CalendarDayStatus.empty,
      level: 1,
      lines: [],
      encouragement: '',
    );
  }

  factory CalendarDaySummary.fromFirestoreMap(
    Map<String, dynamic>? data, {
    int fallbackLevel = 1,
  }) {
    if (data == null) return CalendarDaySummary.empty();

    final fields = [
      data['fajr'] as String?,
      data['zuhr'] as String?,
      data['asr'] as String?,
      data['maghrib'] as String?,
      data['isha'] as String?,
    ];

    var onTime = 0;
    var lateCount = 0;
    var missedCount = 0;
    var qazaCount = 0;

    for (final raw in fields) {
      switch (raw) {
        case 'on_time':
          onTime++;
        case 'late':
          lateCount++;
        case 'missed':
          missedCount++;
        case 'qaza':
          qazaCount++;
      }
    }

    final totalLogged = onTime + lateCount + missedCount + qazaCount;
    if (totalLogged == 0) {
      return CalendarDaySummary.empty();
    }

    final rawLevel = data['level'];
    final level = rawLevel is int ? rawLevel.clamp(1, 20) : fallbackLevel.clamp(1, 20);
    final isTravel = (data['is_travel'] as bool?) ?? false;
    final pendingQaza = (data['pending_qaza_count'] as int?) ?? 0;

    final CalendarDayStatus status;
    final String encouragement;
    if (missedCount > 0 || qazaCount > 0) {
      status = CalendarDayStatus.missed;
      encouragement = 'Stay Steadfast!';
    } else if (lateCount > 0) {
      status = CalendarDayStatus.late;
      encouragement = 'Keep Going!';
    } else if (onTime == 5) {
      status = CalendarDayStatus.perfect;
      encouragement = 'Great Progress!';
    } else {
      status = CalendarDayStatus.late;
      encouragement = 'In Progress';
    }

    final prayersLabel = (missedCount > 0 || qazaCount > 0)
        ? '$onTime On Time, ${missedCount + qazaCount} ${isTravel ? 'Qaza' : 'Missed'}'
        : (lateCount > 0
            ? '$onTime On Time, $lateCount Late'
            : '$onTime/5 Prayers Completed');

    final lines = <CalendarSummaryLine>[
      CalendarSummaryLine(
        text: prayersLabel,
        isCompleted: missedCount == 0 && qazaCount == 0 && lateCount == 0,
        isWarning: lateCount > 0 && missedCount == 0 && qazaCount == 0,
        isMissed: missedCount > 0 || qazaCount > 0,
      ),
    ];

    if (isTravel || pendingQaza > 0) {
      lines.add(
        CalendarSummaryLine(
          text: isTravel
              ? 'Safar Mode · Pending Qaza: $pendingQaza'
              : 'Pending Qaza: $pendingQaza',
          isCompleted: false,
          isWarning: true,
        ),
      );
    }

    // Cumulative tasks based on whichever level was active on that date.
    if (level >= 2) {
      final done = (data['tahajjud'] as bool?) ?? false;
      lines.add(
        CalendarSummaryLine(
          text: 'Tahajjud',
          isCompleted: done,
          isWarning: !done,
        ),
      );
    }
    if (level >= 3) {
      final done = (data['quran'] as bool?) ?? false;
      final quranText = level >= 10
          ? 'Quran: 5 Pages Daily'
          : (level >= 7 ? 'Quran: 2 Pages + Translation' : 'Quran: 1 Page Daily');
      lines.add(
        CalendarSummaryLine(
          text: quranText,
          isCompleted: done,
          isWarning: !done,
        ),
      );
    }
    if (level >= 4) {
      final done = (data['darood'] as bool?) ?? false;
      lines.add(
        CalendarSummaryLine(
          text: 'Azkar & 100 Durood',
          isCompleted: done,
          isWarning: !done,
        ),
      );
    }
    if (level >= 5) {
      final done = (data['sunnat'] as bool?) ?? false;
      lines.add(
        CalendarSummaryLine(
          text: '12 Sunnat-e-Muakkadah',
          isCompleted: done,
          isWarning: !done,
        ),
      );
    }
    if (level >= 6) {
      final done = (data['bedtime'] as bool?) ?? false;
      lines.add(
        CalendarSummaryLine(
          text: 'Surah Mulk & Sleep Azkar',
          isCompleted: done,
          isWarning: !done,
        ),
      );
    }
    if (level >= 8) {
      final done = (data['charity'] as bool?) ?? false;
      lines.add(
        CalendarSummaryLine(
          text: 'Daily Hidden Sadqa',
          isCompleted: done,
          isWarning: !done,
        ),
      );
    }
    if (level >= 9) {
      final done =
          (data['fasting'] as bool?) ?? (data['fast'] as bool?) ?? false;
      lines.add(
        CalendarSummaryLine(
          text: 'Mon & Thu Fasts',
          isCompleted: done,
          isWarning: !done,
        ),
      );
    }
    if (level >= 10) {
      final done = (data['awwabin'] as bool?) ?? false;
      lines.add(
        CalendarSummaryLine(
          text: '6 Rakat Awwabin',
          isCompleted: done,
          isWarning: !done,
        ),
      );
    }

    return CalendarDaySummary(
      status: status,
      level: level,
      lines: lines,
      encouragement: encouragement,
    );
  }

  final CalendarDayStatus status;
  final int level;
  final List<CalendarSummaryLine> lines;
  final String encouragement;

  bool get isEmpty => status == CalendarDayStatus.empty;
  String get prayersLabel => lines.isNotEmpty ? lines.first.text : '';
}

/// Provides deterministic sample daily status and summary records when running
/// offline/in widget tests without Firebase initialized.
class CalendarProgressRepository {
  const CalendarProgressRepository._();

  static const Set<int> _dec2026MyLate = {3, 11, 21};
  static const Set<int> _dec2026MyMissed = {8, 14, 19, 28};

  static const Set<int> _dec2026PartnerLate = {2, 9, 17, 24};
  static const Set<int> _dec2026PartnerMissed = {6, 15, 22};

  static CalendarDayStatus statusFor({
    required DateTime date,
    required bool isPartner,
  }) {
    if (date.year == 2026 && date.month == 12) {
      final lateSet = isPartner ? _dec2026PartnerLate : _dec2026MyLate;
      final missedSet = isPartner ? _dec2026PartnerMissed : _dec2026MyMissed;
      if (lateSet.contains(date.day)) return CalendarDayStatus.late;
      if (missedSet.contains(date.day)) return CalendarDayStatus.missed;
      return CalendarDayStatus.perfect;
    }

    final seed =
        (date.year * 37 + date.month * 17 + date.day * 7 + (isPartner ? 5 : 0)) %
            11;
    if (seed == 2 || seed == 8) return CalendarDayStatus.late;
    if (seed == 5) return CalendarDayStatus.missed;
    return CalendarDayStatus.perfect;
  }

  static CalendarDaySummary summaryFor({
    required DateTime date,
    required bool isPartner,
  }) {
    final status = statusFor(date: date, isPartner: isPartner);
    switch (status) {
      case CalendarDayStatus.perfect:
        return const CalendarDaySummary(
          status: CalendarDayStatus.perfect,
          level: 1,
          lines: [
            CalendarSummaryLine(text: '5 Prayers Completed'),
            CalendarSummaryLine(text: 'Quran Goal: 10 Pages'),
            CalendarSummaryLine(text: '1 Good Deed Recorded', isWarning: true),
          ],
          encouragement: 'Great Progress!',
        );
      case CalendarDayStatus.late:
        return const CalendarDaySummary(
          status: CalendarDayStatus.late,
          level: 1,
          lines: [
            CalendarSummaryLine(text: '4 On Time, 1 Late', isWarning: true),
            CalendarSummaryLine(text: 'Quran Goal: 8 Pages'),
            CalendarSummaryLine(text: '1 Good Deed Recorded', isWarning: true),
          ],
          encouragement: 'Keep Going!',
        );
      case CalendarDayStatus.missed:
        return const CalendarDaySummary(
          status: CalendarDayStatus.missed,
          level: 1,
          lines: [
            CalendarSummaryLine(text: '4 Prayers, 1 Missed', isMissed: true),
            CalendarSummaryLine(text: 'Quran Goal: 4 Pages'),
            CalendarSummaryLine(text: 'Make Tawbah & Continue', isWarning: true),
          ],
          encouragement: 'Stay Steadfast!',
        );
      case CalendarDayStatus.empty:
        return CalendarDaySummary.empty();
    }
  }
}
