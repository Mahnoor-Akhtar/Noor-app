import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../features/levels/models/level_data.dart';
import 'prayer_sync_service.dart';

/// Result returned after evaluating a user's/pair's current level progress.
class StreakEvaluationResult {
  const StreakEvaluationResult({
    required this.currentLevel,
    required this.dayInLevel,
    required this.didBreak,
    required this.didAdvance,
    this.breakReason,
  });

  final int currentLevel;
  final int dayInLevel;
  final bool didBreak;
  final bool didAdvance;
  final String? breakReason;
}

/// Evaluates level durations, farz/late/qaza limits, and cumulative task miss
/// allowances:
/// - Level 1: 21 days, max 10 late, 0 missed farz (unless Safar max 10 qaza)
/// - Level 2+: Tahajjud max 5 misses per level
/// - Level 3+: Quran recitation mandatory (0 misses allowed)
/// - Level 4+: Durood + Azkar max 5 misses per level
/// - Level 9+: Roza (fasts) max 2 misses per level
class StreakLogicService {
  StreakLogicService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _injectedAuth = auth,
        _injectedFirestore = firestore;

  final FirebaseAuth? _injectedAuth;
  final FirebaseFirestore? _injectedFirestore;

  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  static const int maxQazaPerLevel = 10;
  static const int maxTahajjudMissesPerLevel = 5;
  static const int maxDaroodMissesPerLevel = 5;
  static const int maxFastMissesPerLevel = 2;

  /// Pure evaluation helper for unit testing and Firestore reconciliation.
  ///
  /// [completedDayLogs] must contain past day maps (excluding today) starting
  /// from `levelStartDate` up to yesterday.
  static ({
    bool shouldBreak,
    String? reason,
    int lateUsed,
    int qazaUsed,
  }) evaluateLogsForLevel({
    required int level,
    required List<Map<String, dynamic>> completedDayLogs,
  }) {
    final maxLate = LevelDefinition.lateLimitForLevel(level);
    var lateUsed = 0;
    var qazaUsed = 0;
    var tahajjudMisses = 0;
    var daroodMisses = 0;
    var fastMisses = 0;

    for (final data in completedDayLogs) {
      final isTravel = (data['is_travel'] as bool?) ?? false;
      for (final key in const ['fajr', 'zuhr', 'asr', 'maghrib', 'isha']) {
        final status = data[key] as String? ?? 'pending';
        if (status == 'missed' || status == 'pending') {
          if (isTravel) {
            qazaUsed++;
          } else {
            return (
              shouldBreak: true,
              reason: 'A farz prayer was missed without Safar/Bimari mode.',
              lateUsed: lateUsed,
              qazaUsed: qazaUsed,
            );
          }
        } else if (status == 'qaza') {
          qazaUsed++;
        } else if (status == 'late') {
          lateUsed++;
        }
      }

      if (lateUsed > maxLate) {
        return (
          shouldBreak: true,
          reason: 'Late prayer limit ($maxLate) exceeded for Level $level.',
          lateUsed: lateUsed,
          qazaUsed: qazaUsed,
        );
      }
      if (qazaUsed > maxQazaPerLevel) {
        return (
          shouldBreak: true,
          reason: 'Qaza limit ($maxQazaPerLevel) exceeded for Level $level.',
          lateUsed: lateUsed,
          qazaUsed: qazaUsed,
        );
      }

      if (level >= 2 && (data['tahajjud'] as bool?) != true) {
        tahajjudMisses++;
        if (tahajjudMisses > maxTahajjudMissesPerLevel) {
          return (
            shouldBreak: true,
            reason:
                'Tahajjud miss limit ($maxTahajjudMissesPerLevel) exceeded.',
            lateUsed: lateUsed,
            qazaUsed: qazaUsed,
          );
        }
      }

      if (level >= 3 && (data['quran'] as bool?) != true) {
        return (
          shouldBreak: true,
          reason: 'Daily Quran recitation was missed (mandatory).',
          lateUsed: lateUsed,
          qazaUsed: qazaUsed,
        );
      }

      if (level >= 4 && (data['darood'] as bool?) != true) {
        daroodMisses++;
        if (daroodMisses > maxDaroodMissesPerLevel) {
          return (
            shouldBreak: true,
            reason:
                'Durood & Azkar miss limit ($maxDaroodMissesPerLevel) exceeded.',
            lateUsed: lateUsed,
            qazaUsed: qazaUsed,
          );
        }
      }

      if (level >= 6 && (data['bedtime'] as bool?) != true) {
        return (
          shouldBreak: true,
          reason: 'Surah Mulk & bedtime Azkar was missed.',
          lateUsed: lateUsed,
          qazaUsed: qazaUsed,
        );
      }

      if (level >= 8 && (data['charity'] as bool?) != true) {
        return (
          shouldBreak: true,
          reason: 'Daily hidden charity (Sadqa) was missed.',
          lateUsed: lateUsed,
          qazaUsed: qazaUsed,
        );
      }

      if (level >= 9 &&
          ((data['fasting'] as bool?) == false ||
              (data['fast'] as bool?) == false)) {
        fastMisses++;
        if (fastMisses > maxFastMissesPerLevel) {
          return (
            shouldBreak: true,
            reason: 'Roza (fast) miss limit ($maxFastMissesPerLevel) exceeded.',
            lateUsed: lateUsed,
            qazaUsed: qazaUsed,
          );
        }
      }

      if (level >= 10 && (data['awwabin'] as bool?) != true) {
        return (
          shouldBreak: true,
          reason: '6 Rakat Awwabin was missed.',
          lateUsed: lateUsed,
          qazaUsed: qazaUsed,
        );
      }
    }

    return (
      shouldBreak: false,
      reason: null,
      lateUsed: lateUsed,
      qazaUsed: qazaUsed,
    );
  }

  /// Checks Firestore logs since `levelStartDate` for the current user (and
  /// partner if linked), resetting to Level 1 on rule break or advancing to
  /// `currentLevel + 1` once all required days of the level are completed.
  Future<StreakEvaluationResult?> evaluateAndSyncProgress() async {
    if (Firebase.apps.isEmpty || _auth.currentUser == null) return null;
    final uid = _auth.currentUser!.uid;
    final users = _firestore.collection('users');
    final userSnap = await users.doc(uid).get();
    final userData = userSnap.data();
    if (userData == null) return null;

    final currentLevel =
        (userData['currentLevel'] as int?)?.clamp(1, 20) ?? 1;
    final partnerUid = userData['partnerUid'] as String?;
    final rawStart = userData['levelStartDate'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final startDateTime = rawStart is Timestamp
        ? rawStart.toDate()
        : today;
    final levelStart =
        DateTime(startDateTime.year, startDateTime.month, startDateTime.day);
    final daysElapsed = today.difference(levelStart).inDays;

    if (daysElapsed <= 0) {
      return StreakEvaluationResult(
        currentLevel: currentLevel,
        dayInLevel: 1,
        didBreak: false,
        didAdvance: false,
      );
    }

    final startKey = PrayerSyncService.todayDateKey(levelStart);
    final todayKey = PrayerSyncService.todayDateKey(today);
    final levelDef = LevelDefinition.byLevel(currentLevel);

    final myLogs = await _fetchCompletedLogsInRange(uid, startKey, todayKey);
    final myEval = evaluateLogsForLevel(
      level: currentLevel,
      completedDayLogs: myLogs,
    );

    if (myEval.shouldBreak) {
      await _resetBothToLevel1(uid, partnerUid);
      return StreakEvaluationResult(
        currentLevel: 1,
        dayInLevel: 1,
        didBreak: true,
        didAdvance: false,
        breakReason: myEval.reason,
      );
    }

    if (partnerUid != null && partnerUid.isNotEmpty) {
      final partnerLogs =
          await _fetchCompletedLogsInRange(partnerUid, startKey, todayKey);
      final partnerEval = evaluateLogsForLevel(
        level: currentLevel,
        completedDayLogs: partnerLogs,
      );
      if (partnerEval.shouldBreak) {
        await _resetBothToLevel1(uid, partnerUid);
        return StreakEvaluationResult(
          currentLevel: 1,
          dayInLevel: 1,
          didBreak: true,
          didAdvance: false,
          breakReason: 'Partner broke streak: ${partnerEval.reason}',
        );
      }
    }

    // Advance to next level only once all required days of currentLevel complete.
    if (daysElapsed >= levelDef.days && currentLevel < kGameLevels.length) {
      final stars = PrayerSyncService.computeStarRating(
        lateCount: myEval.lateUsed,
        qazaCount: myEval.qazaUsed,
        maxLateAllowed: LevelDefinition.lateLimitForLevel(currentLevel),
      );
      final nextLevel = currentLevel + 1;

      final batch = _firestore.batch();
      batch.set(users.doc(uid), {
        'currentLevel': nextLevel,
        'levelStartDate': Timestamp.fromDate(today),
        'levelStars': {'$currentLevel': stars},
      }, SetOptions(merge: true));

      if (partnerUid != null && partnerUid.isNotEmpty) {
        batch.set(users.doc(partnerUid), {
          'currentLevel': nextLevel,
          'levelStartDate': Timestamp.fromDate(today),
        }, SetOptions(merge: true));
      }
      await batch.commit();

      return StreakEvaluationResult(
        currentLevel: nextLevel,
        dayInLevel: 1,
        didBreak: false,
        didAdvance: true,
      );
    }

    return StreakEvaluationResult(
      currentLevel: currentLevel,
      dayInLevel: (daysElapsed + 1).clamp(1, levelDef.days),
      didBreak: false,
      didAdvance: false,
    );
  }

  Future<List<Map<String, dynamic>>> _fetchCompletedLogsInRange(
    String uid,
    String startKey,
    String todayKey,
  ) async {
    final query = await _firestore
        .collection('daily_logs')
        .where('uid', isEqualTo: uid)
        .get();

    final logs = <Map<String, dynamic>>[];
    for (final doc in query.docs) {
      final data = doc.data();
      final date = data['date'] as String?;
      if (date != null &&
          date.compareTo(startKey) >= 0 &&
          date.compareTo(todayKey) < 0) {
        logs.add(data);
      }
    }
    return logs;
  }

  Future<void> _resetBothToLevel1(String uid, String? partnerUid) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final users = _firestore.collection('users');
    final batch = _firestore.batch();

    batch.set(users.doc(uid), {
      'currentLevel': 1,
      'levelStartDate': Timestamp.fromDate(today),
    }, SetOptions(merge: true));

    if (partnerUid != null && partnerUid.isNotEmpty) {
      batch.set(users.doc(partnerUid), {
        'currentLevel': 1,
        'levelStartDate': Timestamp.fromDate(today),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }
}
