/// The five daily obligatory prayers tracked on the Noor progress screen.
enum PrayerName {
  fajr('Fajr'),
  zuhr('Zuhr'),
  asr('Asr'),
  maghrib('Maghrib'),
  isha('Isha');

  const PrayerName(this.label);

  final String label;
}

/// Completion state for each daily prayer.
enum PrayerStatus {
  onTime,
  late,
  missed,
  pending;

  PrayerStatus next() {
    switch (this) {
      case PrayerStatus.onTime:
        return PrayerStatus.late;
      case PrayerStatus.late:
        return PrayerStatus.missed;
      case PrayerStatus.missed:
        return PrayerStatus.pending;
      case PrayerStatus.pending:
        return PrayerStatus.onTime;
    }
  }
}

/// Daily prayer status snapshot for a user or partner.
class DailyPrayerProgress {
  const DailyPrayerProgress({
    required this.statuses,
  });

  /// Empty all-pending state used before Firestore data is logged for today.
  factory DailyPrayerProgress.allPending() {
    return const DailyPrayerProgress(
      statuses: {
        PrayerName.fajr: PrayerStatus.pending,
        PrayerName.zuhr: PrayerStatus.pending,
        PrayerName.asr: PrayerStatus.pending,
        PrayerName.maghrib: PrayerStatus.pending,
        PrayerName.isha: PrayerStatus.pending,
      },
    );
  }

  /// Default "My Progress" state matching `Progress.png` (all 5 on time).
  factory DailyPrayerProgress.allOnTime() {
    return const DailyPrayerProgress(
      statuses: {
        PrayerName.fajr: PrayerStatus.onTime,
        PrayerName.zuhr: PrayerStatus.onTime,
        PrayerName.asr: PrayerStatus.onTime,
        PrayerName.maghrib: PrayerStatus.onTime,
        PrayerName.isha: PrayerStatus.onTime,
      },
    );
  }

  /// Default "Partner's Progress" state matching `Progress.png` (4 on time, Isha late).
  factory DailyPrayerProgress.partnerSample() {
    return const DailyPrayerProgress(
      statuses: {
        PrayerName.fajr: PrayerStatus.onTime,
        PrayerName.zuhr: PrayerStatus.onTime,
        PrayerName.asr: PrayerStatus.onTime,
        PrayerName.maghrib: PrayerStatus.onTime,
        PrayerName.isha: PrayerStatus.late,
      },
    );
  }

  final Map<PrayerName, PrayerStatus> statuses;

  PrayerStatus statusOf(PrayerName prayer) =>
      statuses[prayer] ?? PrayerStatus.pending;

  DailyPrayerProgress withStatus(PrayerName prayer, PrayerStatus status) {
    return DailyPrayerProgress(
      statuses: {
        ...statuses,
        prayer: status,
      },
    );
  }
}
