import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../features/progress/models/prayer_progress.dart';

/// Reads, streams, and persists daily prayer progress in `daily_logs/{uid}_{YYYY-MM-DD}`.
class PrayerSyncService {
  PrayerSyncService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _injectedAuth = auth,
        _injectedFirestore = firestore;

  final FirebaseAuth? _injectedAuth;
  final FirebaseFirestore? _injectedFirestore;

  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  bool get isAvailable => Firebase.apps.isNotEmpty && _auth.currentUser != null;

  static String todayDateKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String statusToString(
    PrayerStatus status, {
    bool isTravel = false,
  }) {
    switch (status) {
      case PrayerStatus.onTime:
        return 'on_time';
      case PrayerStatus.late:
        return 'late';
      case PrayerStatus.missed:
        return isTravel ? 'qaza' : 'missed';
      case PrayerStatus.pending:
        return 'pending';
    }
  }

  static PrayerStatus statusFromString(Object? value) {
    switch (value) {
      case 'on_time':
        return PrayerStatus.onTime;
      case 'late':
        return PrayerStatus.late;
      case 'missed':
      case 'qaza':
        return PrayerStatus.missed;
      default:
        return PrayerStatus.pending;
    }
  }

  static DailyPrayerProgress progressFromMap(Map<String, dynamic>? data) {
    if (data == null) {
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
    return DailyPrayerProgress(
      statuses: {
        PrayerName.fajr: statusFromString(data['fajr']),
        PrayerName.zuhr: statusFromString(data['zuhr']),
        PrayerName.asr: statusFromString(data['asr']),
        PrayerName.maghrib: statusFromString(data['maghrib']),
        PrayerName.isha: statusFromString(data['isha']),
      },
    );
  }

  Stream<DailyPrayerProgress> watchTodayProgress(String uid) {
    final docId = '${uid}_${todayDateKey()}';
    return _firestore.collection('daily_logs').doc(docId).snapshots().map(
          (snap) => progressFromMap(snap.data()),
        );
  }

  /// Streams today's raw `daily_logs/{uid}_{YYYY-MM-DD}` map (for extra level tasks).
  Stream<Map<String, dynamic>?> watchTodayRawMap(String uid) {
    final docId = '${uid}_${todayDateKey()}';
    return _firestore
        .collection('daily_logs')
        .doc(docId)
        .snapshots()
        .map((snap) => snap.data());
  }

  /// Streams today's full prayer progress and `is_travel` flag for [uid].
  Stream<({DailyPrayerProgress progress, bool isTravel})> watchTodayLog(
    String uid,
  ) {
    final docId = '${uid}_${todayDateKey()}';
    return _firestore.collection('daily_logs').doc(docId).snapshots().map(
          (snap) {
            final data = snap.data();
            return (
              progress: progressFromMap(data),
              isTravel: (data?['is_travel'] as bool?) ?? false,
            );
          },
        );
  }

  /// Counts `qaza` prayers logged on previous days during [level] for [uid].
  Future<int> getPriorQazaCountInLevel(String uid, {required int level}) async {
    final today = todayDateKey();
    final query = await _firestore
        .collection('daily_logs')
        .where('uid', isEqualTo: uid)
        .get();

    var qazaTotal = 0;
    for (final doc in query.docs) {
      final data = doc.data();
      final date = data['date'] as String?;
      final docLevel = data['level'] as int?;
      if (date == null || date == today) continue;
      if (docLevel != null && docLevel != level) continue;
      for (final key in const ['fajr', 'zuhr', 'asr', 'maghrib', 'isha']) {
        if (data[key] == 'qaza') qazaTotal++;
      }
    }
    return qazaTotal;
  }

  /// Resets both the current user and their linked partner to Level 1.
  Future<void> resetPairToLevel1() async {
    if (!isAvailable) return;
    final uid = _auth.currentUser!.uid;
    final users = _firestore.collection('users');
    final mySnap = await users.doc(uid).get();
    final partnerUid = mySnap.data()?['partnerUid'] as String?;

    final batch = _firestore.batch();
    batch.set(users.doc(uid), {
      'currentLevel': 1,
      'levelStartDate': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (partnerUid != null && partnerUid.isNotEmpty) {
      batch.set(users.doc(partnerUid), {
        'currentLevel': 1,
        'levelStartDate': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  /// Streams all `daily_logs` documents for [uid], keyed by `YYYY-MM-DD`.
  Stream<Map<String, Map<String, dynamic>>> watchUserLogsByDate(String uid) {
    return _firestore
        .collection('daily_logs')
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((query) {
          final map = <String, Map<String, dynamic>>{};
          for (final doc in query.docs) {
            final data = doc.data();
            final date = data['date'] as String?;
            if (date != null && date.isNotEmpty) {
              map[date] = data;
            }
          }
          return map;
        });
  }

  Future<({DailyPrayerProgress progress, bool isTravel})?>
      loadMyTodayProgress() async {
    if (!isAvailable) return null;
    final uid = _auth.currentUser!.uid;
    final docId = '${uid}_${todayDateKey()}';
    final snap = await _firestore.collection('daily_logs').doc(docId).get();
    if (!snap.exists) return null;
    final data = snap.data();
    return (
      progress: progressFromMap(data),
      isTravel: (data?['is_travel'] as bool?) ?? false,
    );
  }

  Future<void> saveMyTodayProgress({
    required DailyPrayerProgress progress,
    bool? isTravel,
    int? pendingQazaCount,
    int? level,
  }) async {
    if (!isAvailable) return;
    final uid = _auth.currentUser!.uid;
    final date = todayDateKey();
    final docId = '${uid}_$date';

    var resolvedLevel = level;
    if (resolvedLevel == null) {
      try {
        final userDoc = await _firestore.collection('users').doc(uid).get();
        final rawLevel = userDoc.data()?['currentLevel'];
        if (rawLevel is int) resolvedLevel = rawLevel;
      } catch (_) {
        // Keep null if offline; summary falls back to user's currentLevel.
      }
    }

    final travel = isTravel ?? false;
    final payload = <String, dynamic>{
      'uid': uid,
      'date': date,
      'fajr': statusToString(
        progress.statusOf(PrayerName.fajr),
        isTravel: travel,
      ),
      'zuhr': statusToString(
        progress.statusOf(PrayerName.zuhr),
        isTravel: travel,
      ),
      'asr': statusToString(
        progress.statusOf(PrayerName.asr),
        isTravel: travel,
      ),
      'maghrib': statusToString(
        progress.statusOf(PrayerName.maghrib),
        isTravel: travel,
      ),
      'isha': statusToString(
        progress.statusOf(PrayerName.isha),
        isTravel: travel,
      ),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (resolvedLevel != null) payload['level'] = resolvedLevel;
    if (isTravel != null) payload['is_travel'] = isTravel;
    if (pendingQazaCount != null) {
      payload['pending_qaza_count'] = pendingQazaCount;
    }

    await _firestore
        .collection('daily_logs')
        .doc(docId)
        .set(payload, SetOptions(merge: true));
  }

  /// Saves a cumulative level task completion flag (e.g. `tahajjud`, `quran`,
  /// `darood`, `sunnat`, `fast`) into today's `daily_logs/{uid}_{YYYY-MM-DD}`.
  Future<void> saveTaskStatus({
    required String taskKey,
    required bool isDone,
    required int level,
  }) async {
    if (!isAvailable) return;
    final uid = _auth.currentUser!.uid;
    final date = todayDateKey();
    final docId = '${uid}_$date';
    await _firestore.collection('daily_logs').doc(docId).set({
      'uid': uid,
      'date': date,
      'level': level,
      taskKey: isDone,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Calculates a 1–3 star rating upon completing a level based on late & qaza counts.
  static int computeStarRating({
    required int lateCount,
    required int qazaCount,
    required int maxLateAllowed,
  }) {
    final threeStarLateCap = maxLateAllowed == 0 ? 0 : (maxLateAllowed * 0.25).floor();
    final twoStarLateCap = maxLateAllowed == 0 ? 0 : (maxLateAllowed * 0.60).floor();

    if (qazaCount == 0 && lateCount <= threeStarLateCap) {
      return 3;
    }
    if (qazaCount <= 3 && lateCount <= twoStarLateCap) {
      return 2;
    }
    return 1;
  }

  /// Persists the earned star rating (1–3) for [level] and advances `currentLevel`
  /// in `users/{uid}` when the level is completed.
  Future<int> completeLevel({
    required int level,
    required int lateCount,
    required int qazaCount,
    required int maxLateAllowed,
  }) async {
    final stars = computeStarRating(
      lateCount: lateCount,
      qazaCount: qazaCount,
      maxLateAllowed: maxLateAllowed,
    );
    if (!isAvailable) return stars;

    final uid = _auth.currentUser!.uid;
    final nextLevel = (level + 1).clamp(1, 20);
    await _firestore.collection('users').doc(uid).set({
      'currentLevel': nextLevel,
      'levelStars': {
        '$level': stars,
      },
    }, SetOptions(merge: true));
    return stars;
  }
}
