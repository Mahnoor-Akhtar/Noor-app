import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import '../../../services/prayer_sync_service.dart';
import '../../auth/widgets/cosmic_glass_card.dart';
import '../../progress/models/prayer_progress.dart';
import '../painters/daily_prayer_backdrop_painter.dart';
import '../painters/daily_prayer_icons_painter.dart';

/// Daily Prayer / Daily Input screen faithfully recreating `form daily.png`:
/// cosmic night sky, upper-right moon & illuminated mosque, golden arch with
/// cupped dua hands, `Daily Prayer / TRACK YOUR PRAYERS` header, frosted
/// glassmorphism prayer tracker with `Safar / Bimari Mode` toggle, interactive
/// `On Time` / `Late` / `Missed` pills for all five daily prayers, and live
/// `Pending Qaza` counter card.
class NoorDailyPrayerScreen extends StatefulWidget {
  const NoorDailyPrayerScreen({
    super.key,
    this.level = 1,
    this.initialSafarMode = true,
    this.initialProgress,
    this.basePendingQaza = 1,
    this.maxPendingQaza = 10,
    this.onSafarModeChanged,
    this.onPrayerStatusChanged,
    this.onBackTap,
  });

  /// Selected level opened from the Noor Level Map (1..10).
  final int level;

  final bool initialSafarMode;
  final DailyPrayerProgress? initialProgress;
  final int basePendingQaza;
  final int maxPendingQaza;
  final ValueChanged<bool>? onSafarModeChanged;
  final void Function(PrayerName prayer, PrayerStatus status)?
      onPrayerStatusChanged;
  final VoidCallback? onBackTap;

  @override
  State<NoorDailyPrayerScreen> createState() => _NoorDailyPrayerScreenState();
}

class _NoorDailyPrayerScreenState extends State<NoorDailyPrayerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final DailyPrayerBackdropPainter _backdropPainter;
  final PrayerSyncService _syncService = PrayerSyncService();
  final AuthService _authService = AuthService();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<({DailyPrayerProgress progress, bool isTravel})>? _logSub;
  String? _activeUid;

  late bool _safarMode;
  late int _basePendingQaza;
  late DailyPrayerProgress _progress;

  bool get _hasFirebase => Firebase.apps.isNotEmpty;

  static const DailyPrayerProgress _defaultFormProgress = DailyPrayerProgress(
    statuses: {
      PrayerName.fajr: PrayerStatus.onTime,
      PrayerName.zuhr: PrayerStatus.pending,
      PrayerName.asr: PrayerStatus.late,
      PrayerName.maghrib: PrayerStatus.pending,
      PrayerName.isha: PrayerStatus.missed,
    },
  );

  @override
  void initState() {
    super.initState();
    _safarMode = _hasFirebase ? false : widget.initialSafarMode;
    _basePendingQaza = _hasFirebase ? 0 : widget.basePendingQaza;
    _progress = widget.initialProgress ??
        (_hasFirebase ? DailyPrayerProgress.allPending() : _defaultFormProgress);
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _backdropPainter = DailyPrayerBackdropPainter(
      ambientAnimation: _ambientController,
    );
    _startFirestoreSync();
  }

  void _startFirestoreSync() {
    if (!_hasFirebase || widget.initialProgress != null) return;
    _authSub = _authService.authStateChanges.listen((user) async {
      if (user == null) {
        _activeUid = null;
        await _logSub?.cancel();
        _logSub = null;
        return;
      }
      if (_activeUid == user.uid) return;
      _activeUid = user.uid;

      try {
        final priorQaza = await _syncService.getPriorQazaCountInLevel(
          user.uid,
          level: widget.level,
        );
        if (mounted) {
          setState(() => _basePendingQaza = priorQaza);
        }
      } catch (_) {
        // Keep 0 if offline.
      }

      await _logSub?.cancel();
      _logSub = _syncService.watchTodayLog(user.uid).listen((record) {
        if (!mounted) return;
        setState(() {
          _progress = record.progress;
          _safarMode = record.isTravel;
        });
      }, onError: (_, _) {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _ambientController.stop();
    } else if (!_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _logSub?.cancel();
    _ambientController.dispose();
    super.dispose();
  }

  int get _rawPendingQazaCount {
    final missedToday = PrayerName.values
        .where((p) => _progress.statusOf(p) == PrayerStatus.missed)
        .length;
    return _basePendingQaza + missedToday;
  }

  int get _pendingQazaCount =>
      _rawPendingQazaCount.clamp(0, widget.maxPendingQaza);

  Future<void> _persistToFirestore({bool checkStreakBreak = false}) async {
    if (!_hasFirebase) return;
    if (!_syncService.isAvailable) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Not signed in. Please Sign Out and Login again.',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Color(0xFF7A1238),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    try {
      await _syncService.saveMyTodayProgress(
        progress: _progress,
        isTravel: _safarMode,
        pendingQazaCount: _pendingQazaCount,
        level: widget.level,
      );

      if (checkStreakBreak) {
        final hasMissedOutsideSafar = !_safarMode &&
            PrayerName.values
                .any((p) => _progress.statusOf(p) == PrayerStatus.missed);
        final exceededQazaLimit = _rawPendingQazaCount > widget.maxPendingQaza;

        if (hasMissedOutsideSafar || exceededQazaLimit) {
          await _syncService.resetPairToLevel1();
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  exceededQazaLimit
                      ? 'Qaza limit (10) exceeded! Streak reset to Level 1.'
                      : 'Prayer missed without Safar Mode! Streak reset to Level 1.',
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: const Color(0xFF7A1238),
                behavior: SnackBarBehavior.floating,
              ),
            );
          return;
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Saved to database',
              style: TextStyle(color: Colors.white),
            ),
            duration: Duration(milliseconds: 900),
            backgroundColor: Color(0xFF3E1478),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AuthService.getErrorMessage(e),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF7A1238),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _toggleSafarMode() {
    setState(() => _safarMode = !_safarMode);
    widget.onSafarModeChanged?.call(_safarMode);
    _persistToFirestore();
  }

  void _selectStatus(PrayerName prayer, PrayerStatus status) {
    final current = _progress.statusOf(prayer);
    final next = current == status ? PrayerStatus.pending : status;
    setState(() {
      _progress = _progress.withStatus(prayer, next);
    });
    widget.onPrayerStatusChanged?.call(prayer, next);
    _persistToFirestore(checkStreakBreak: next == PrayerStatus.missed);
  }

  void _handleBack() {
    if (widget.onBackTap != null) {
      widget.onBackTap!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        key: ValueKey('daily_prayer_level_${widget.level}'),
        backgroundColor: const Color(0xFF060014),
        body: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _backdropPainter,
                isComplex: true,
                willChange: true,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final horizontalMargin = math.max(w * 0.038, (w - 460) * 0.5);
                final safeTop = MediaQuery.paddingOf(context).top;
                final archSize = (w * 0.22).clamp(68.0, 96.0);
                final titleFontSize = (w * 0.088).clamp(26.0, 36.0);
                final headerTopPad = safeTop + math.max(h * 0.018, 12.0);
                final cardTopGap = (h * 0.068).clamp(32.0, 62.0);
                final cardGap = (h * 0.022).clamp(14.0, 22.0);
                final rowSpacing = (h * 0.020).clamp(12.0, 20.0);
                final headerMaxWidth = math.min(w * 0.53, 250.0);

                return ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false,
                  ),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalMargin,
                      headerTopPad,
                      horizontalMargin,
                      math.max(h * 0.095, 68.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: headerMaxWidth),
                            child: _DailyHeaderBlock(
                              archSize: archSize,
                              titleFontSize: titleFontSize,
                              onBackTap: _handleBack,
                            ),
                          ),
                        ),
                        SizedBox(height: cardTopGap),
                        CosmicGlassCard(
                          padding: const EdgeInsets.fromLTRB(16, 15, 16, 18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SafarBimariRow(
                                enabled: _safarMode,
                                onToggle: _toggleSafarMode,
                              ),
                              const SizedBox(height: 12),
                              Container(
                                height: 1,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0x10FFFFFF),
                                      Color(0x48E2C2FF),
                                      Color(0x10FFFFFF),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: rowSpacing),
                              for (var i = 0; i < PrayerName.values.length; i++) ...[
                                _PrayerInputRow(
                                  prayer: PrayerName.values[i],
                                  selectedStatus:
                                      _progress.statusOf(PrayerName.values[i]),
                                  onSelectStatus: (status) => _selectStatus(
                                    PrayerName.values[i],
                                    status,
                                  ),
                                ),
                                if (i < PrayerName.values.length - 1)
                                  SizedBox(height: rowSpacing),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: cardGap),
                        _PendingQazaCard(
                          pendingCount: _pendingQazaCount,
                          maxCount: widget.maxPendingQaza,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyHeaderBlock extends StatelessWidget {
  const _DailyHeaderBlock({
    required this.archSize,
    required this.titleFontSize,
    required this.onBackTap,
  });

  final double archSize;
  final double titleFontSize;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GlassBackButton(onTap: onBackTap),
            const SizedBox(width: 10),
            DuaHandsArchPainter(size: archSize),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Daily Prayer',
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: titleFontSize,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.05,
                letterSpacing: 0.2,
                shadows: const [
                  Shadow(
                    color: Color(0x70D48CFF),
                    blurRadius: 14,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 1,
                color: const Color(0x66E4CCFF),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'TRACK YOUR PRAYERS',
                    maxLines: 1,
                    style: TextStyle(
                      color: Color(0xFFE7DAFA),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0x66E4CCFF),
                        Color(0x00E4CCFF),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlassBackButton extends StatelessWidget {
  const _GlassBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('daily_prayer_back_button'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0x552E0B63),
          border: Border.all(color: const Color(0x88D7B2FF), width: 1.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x557B20D9),
              blurRadius: 10,
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 16,
        ),
      ),
    );
  }
}

class _SafarBimariRow extends StatelessWidget {
  const _SafarBimariRow({
    required this.enabled,
    required this.onToggle,
  });

  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [
                Color(0x886420B5),
                Color(0x66360D6E),
              ],
            ),
            border: Border.all(
              color: const Color(0x66BA7BFF),
              width: 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x449B35FF),
                blurRadius: 10,
              ),
            ],
          ),
          child: Center(
            child: Transform.rotate(
              angle: 0.45,
              child: const Icon(
                Icons.airplanemode_active_rounded,
                color: Color(0xFFE7AEFF),
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Safar / Bimari Mode',
              maxLines: 1,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.15,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          key: const Key('safar_bimari_switch'),
          onTap: onToggle,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: 56,
            height: 30,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: enabled
                    ? const [Color(0xFF5D14CF), Color(0xFF9E42FF)]
                    : const [Color(0x66270954), Color(0x663D127C)],
              ),
              border: Border.all(
                color: enabled
                    ? const Color(0xD8E3B5FF)
                    : const Color(0x669E68D9),
                width: 1.2,
              ),
              boxShadow: enabled
                  ? const [
                      BoxShadow(
                        color: Color(0x999B35FF),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment:
                  enabled ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: enabled ? Colors.white : const Color(0xFFD2B4F5),
                  boxShadow: enabled
                      ? const [
                          BoxShadow(
                            color: Color(0xBBFFFFFF),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PrayerInputRow extends StatelessWidget {
  const _PrayerInputRow({
    required this.prayer,
    required this.selectedStatus,
    required this.onSelectStatus,
  });

  final PrayerName prayer;
  final PrayerStatus selectedStatus;
  final ValueChanged<PrayerStatus> onSelectStatus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DailyPrayerRowIcon(prayer: prayer, size: 30),
        const SizedBox(width: 9),
        SizedBox(
          width: 68,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              prayer.label,
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _StatusPillButton(
                  key: Key('prayer_${prayer.name}_onTime'),
                  label: 'On Time',
                  status: PrayerStatus.onTime,
                  isSelected: selectedStatus == PrayerStatus.onTime,
                  onTap: () => onSelectStatus(PrayerStatus.onTime),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _StatusPillButton(
                  key: Key('prayer_${prayer.name}_late'),
                  label: 'Late',
                  status: PrayerStatus.late,
                  isSelected: selectedStatus == PrayerStatus.late,
                  onTap: () => onSelectStatus(PrayerStatus.late),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _StatusPillButton(
                  key: Key('prayer_${prayer.name}_missed'),
                  label: 'Missed',
                  status: PrayerStatus.missed,
                  isSelected: selectedStatus == PrayerStatus.missed,
                  onTap: () => onSelectStatus(PrayerStatus.missed),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusPillButton extends StatelessWidget {
  const _StatusPillButton({
    super.key,
    required this.label,
    required this.status,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final PrayerStatus status;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (fillGradient, borderColor, glowColor) = switch (status) {
      PrayerStatus.onTime => isSelected
          ? (
              const [Color(0xE813C751), Color(0xE80A8F38)],
              const Color(0xFF78FF9F),
              const Color(0xAA1FE864),
            )
          : (
              const [Color(0x990D4A26), Color(0x9908321A)],
              const Color(0xCC1DB455),
              Colors.transparent,
            ),
      PrayerStatus.late => isSelected
          ? (
              const [Color(0xE8D69512), Color(0xE89F6608)],
              const Color(0xFFFFE47A),
              const Color(0xAAFFC42E),
            )
          : (
              const [Color(0x8C593D09), Color(0x8C3D2804)],
              const Color(0xCCBA8A1A),
              Colors.transparent,
            ),
      PrayerStatus.missed => isSelected
          ? (
              const [Color(0xE8DB2140), Color(0xE8A1102A)],
              const Color(0xFFFF889C),
              const Color(0xAAFF3B5C),
            )
          : (
              const [Color(0x8C5E1022), Color(0x8C420917)],
              const Color(0xCCC42742),
              Colors.transparent,
            ),
      PrayerStatus.pending => (
          const [Color(0x66270954), Color(0x66270954)],
          const Color(0x66BA7BFF),
          Colors.transparent,
        ),
    };

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 31,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: fillGradient,
          ),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.65 : 1.05,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: glowColor,
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.2,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingQazaCard extends StatelessWidget {
  const _PendingQazaCard({
    required this.pendingCount,
    required this.maxCount,
  });

  final int pendingCount;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    return CosmicGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Color(0x66A845FF),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Color(0xFFC87DFF),
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 1,
            height: 26,
            color: const Color(0x55D4B4FF),
          ),
          const SizedBox(width: 14),
          const Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Pending Qaza:',
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$pendingCount/$maxCount',
            key: const Key('pending_qaza_value'),
            style: const TextStyle(
              color: Color(0xFFFFD83B),
              fontSize: 27,
              fontWeight: FontWeight.w700,
              height: 1.0,
              shadows: [
                Shadow(
                  color: Color(0xAAFFAE19),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
