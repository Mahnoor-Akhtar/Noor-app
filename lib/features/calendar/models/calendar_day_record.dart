/// Daily completion status shown as glowing circular rings on the Calendar.
enum CalendarDayStatus {
  perfect,
  late,
  missed,
}

/// Summary details displayed in the Day Summary card for a selected date.
class CalendarDaySummary {
  const CalendarDaySummary({
    required this.status,
    required this.prayersLabel,
    required this.quranLabel,
    required this.deedLabel,
    required this.encouragement,
  });

  final CalendarDayStatus status;
  final String prayersLabel;
  final String quranLabel;
  final String deedLabel;
  final String encouragement;
}

/// Provides deterministic daily status and summary records for both
/// My Calendar and Partner's Calendar, matching `Chlender.png` for Dec 2026.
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

    final seed = (date.year * 37 + date.month * 17 + date.day * 7 + (isPartner ? 5 : 0)) % 11;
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
          prayersLabel: '5 Prayers Completed',
          quranLabel: 'Quran Goal: 10 Pages',
          deedLabel: '1 Good Deed Recorded',
          encouragement: 'Great Progress!',
        );
      case CalendarDayStatus.late:
        return const CalendarDaySummary(
          status: CalendarDayStatus.late,
          prayersLabel: '4 On Time, 1 Late',
          quranLabel: 'Quran Goal: 8 Pages',
          deedLabel: '1 Good Deed Recorded',
          encouragement: 'Keep Going!',
        );
      case CalendarDayStatus.missed:
        return const CalendarDaySummary(
          status: CalendarDayStatus.missed,
          prayersLabel: '4 Prayers, 1 Missed',
          quranLabel: 'Quran Goal: 4 Pages',
          deedLabel: 'Make Tawbah & Continue',
          encouragement: 'Stay Steadfast!',
        );
    }
  }
}
