import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import '../../../services/prayer_sync_service.dart';

import '../../calendar/screens/calendar_screen.dart';
import '../../daily_prayer/screens/daily_prayer_screen.dart';
import '../../level2/painters/level2_backdrop_painter.dart';
import '../../level2/painters/level2_card_painters.dart';
import '../../level2/widgets/level_task_widgets.dart';
import '../../level3/painters/level3_task_painters.dart';
import '../../levels/widgets/profile_dropdown_menu.dart';
import '../../partner/screens/partner_code_screen.dart';
import '../../progress/models/prayer_progress.dart';
import '../../progress/screens/progress_screen.dart';

/// Level 5: Taqwa screen faithfully recreating `assets/5.png`:
/// - **5 Daily Prayer Fields** (`Fajr`, `Zuhr`, `Asr`, `Maghrib`, `Isha`):
///   tapping any prayer opens the Level 1 Daily Task Form.
/// - **Task 2: Tahajjud** directly under Task 1 matching Level 2's style,
///   with a **"Done"** button -> green completed/tick state.
/// - **Darood** below Tahajjud matching Level 3's Darood field, with **"Done"**
///   -> green completed/tick state.
/// - **Quran** (`Recite 1 page of Quran daily`) with **"Done"** -> green completed/tick state.
/// - **12 Sunnah Muakkadah** with **"Done"** -> green completed/tick state.
class NoorLevel5Screen extends StatefulWidget {
  const NoorLevel5Screen({
    super.key,
    this.initialTahajjudCompleted = false,
    this.initialDaroodCompleted = false,
    this.initialQuranCompleted = false,
    this.initialSunnatCompleted = false,
    this.onPrayerTap,
    this.onTahajjudDoneChanged,
    this.onDaroodDoneChanged,
    this.onQuranDoneChanged,
    this.onSunnatDoneChanged,
    this.onBackTap,
    this.onSettingsTap,
  });

  final bool initialTahajjudCompleted;
  final bool initialDaroodCompleted;
  final bool initialQuranCompleted;
  final bool initialSunnatCompleted;
  final ValueChanged<PrayerName>? onPrayerTap;
  final ValueChanged<bool>? onTahajjudDoneChanged;
  final ValueChanged<bool>? onDaroodDoneChanged;
  final ValueChanged<bool>? onQuranDoneChanged;
  final ValueChanged<bool>? onSunnatDoneChanged;
  final VoidCallback? onBackTap;
  final VoidCallback? onSettingsTap;

  @override
  State<NoorLevel5Screen> createState() => _NoorLevel5ScreenState();
}

class _NoorLevel5ScreenState extends State<NoorLevel5Screen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final Level2BackdropPainter _backdropPainter;
  final AuthService _authService = AuthService();
  final PrayerSyncService _syncService = PrayerSyncService();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<Map<String, dynamic>?>? _logSub;
  String? _activeUid;
  late bool _tahajjudCompleted;
  late bool _daroodCompleted;
  late bool _quranCompleted;
  late bool _sunnatCompleted;

  @override
  void initState() {
    super.initState();
    _tahajjudCompleted = widget.initialTahajjudCompleted;
    _daroodCompleted = widget.initialDaroodCompleted;
    _quranCompleted = widget.initialQuranCompleted;
    _sunnatCompleted = widget.initialSunnatCompleted;
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _backdropPainter = Level2BackdropPainter(
      ambientAnimation: _ambientController,
      bottomVariant: LevelBackdropBottom.lakeAndFlowers,
    );
    _startSync();
  }

  void _startSync() {
    if (Firebase.apps.isEmpty) return;
    _authSub = _authService.authStateChanges.listen((user) async {
      if (user == null) {
        _activeUid = null;
        await _logSub?.cancel();
        _logSub = null;
        return;
      }
      if (_activeUid == user.uid) return;
      _activeUid = user.uid;
      await _logSub?.cancel();
      _logSub = _syncService.watchTodayRawMap(user.uid).listen((data) {
        if (!mounted || data == null) return;
        setState(() {
          if (!widget.initialTahajjudCompleted) {
            _tahajjudCompleted = (data['tahajjud'] as bool?) ?? false;
          }
          if (!widget.initialDaroodCompleted) {
            _daroodCompleted = (data['darood'] as bool?) ?? false;
          }
          if (!widget.initialQuranCompleted) {
            _quranCompleted = (data['quran'] as bool?) ?? false;
          }
          if (!widget.initialSunnatCompleted) {
            _sunnatCompleted = (data['sunnat'] as bool?) ?? false;
          }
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

  void _handleBack() {
    if (widget.onBackTap != null) {
      widget.onBackTap!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleSettingsTap() {
    if (widget.onSettingsTap != null) {
      widget.onSettingsTap!();
      return;
    }
    showProfileGlassMenu(
      context,
      onInviteFriendTap: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 380),
            pageBuilder: (_, _, _) => const NoorPartnerCodeScreen(),
            transitionsBuilder: (_, animation, _, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      },
      onProgressTap: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 380),
            pageBuilder: (_, _, _) => const NoorProgressScreen(),
            transitionsBuilder: (_, animation, _, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      },
      onCalendarTap: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 380),
            pageBuilder: (_, _, _) => const NoorCalendarScreen(),
            transitionsBuilder: (_, animation, _, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      },
    );
  }

  void _openDailyPrayerForm([PrayerName? prayer]) {
    if (widget.onPrayerTap != null && prayer != null) {
      widget.onPrayerTap!(prayer);
      return;
    }
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) => const NoorDailyPrayerScreen(level: 1),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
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
        key: const ValueKey('level_5_screen'),
        backgroundColor: const Color(0xFF050014),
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
                final safeTop = MediaQuery.paddingOf(context).top;
                final safeBottom = MediaQuery.paddingOf(context).bottom;
                final horizontalMargin = math.max(w * 0.036, (w - 440) * 0.5);
                final archRise = (h * 0.072).clamp(54.0, 68.0);
                final cardTopGap = (h * 0.115).clamp(50.0, 114.0);
                final titleSize = (w * 0.066).clamp(21.0, 27.0);

                return ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false,
                  ),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalMargin,
                      safeTop + 10,
                      horizontalMargin,
                      safeBottom + math.max(h * 0.065, 42.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _Level5GlassIconButton(
                              key: const Key('level5_back_button'),
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: _handleBack,
                            ),
                            _Level5GlassIconButton(
                              key: const Key('level5_settings_button'),
                              icon: Icons.settings_outlined,
                              onTap: _handleSettingsTap,
                            ),
                          ],
                        ),
                        SizedBox(height: cardTopGap),
                        _GoldArchMainCard(
                          archRise: archRise,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: archRise * 0.34),
                              const Icon(
                                Icons.calendar_month_rounded,
                                color: Colors.white,
                                size: 34,
                                shadows: [
                                  Shadow(
                                    color: Color(0xAAFFD26A),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Level 5: Taqwa',
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: 'serif',
                                    color: Colors.white,
                                    fontSize: titleSize,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                    shadows: const [
                                      Shadow(
                                        color: Color(0x88FFA826),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const _GoldDaysPill(daysLabel: '30 Days'),
                              const SizedBox(height: 16),

                              // Task 1: 5 Daily Prayer Fields -> Level 1 Daily Task Form.
                              _Level5PrayersSection(
                                onPrayerTap: _openDailyPrayerForm,
                              ),
                              const SizedBox(height: 12),

                              // Task 2: Tahajjud directly under Task 1 (Level 2 style).
                              TahajjudTaskCard(
                                key: const Key('level5_tahajjud_card'),
                                ambientAnimation: _ambientController,
                                isCompleted: _tahajjudCompleted,
                                onDoneTap: () {
                                  setState(() =>
                                      _tahajjudCompleted = !_tahajjudCompleted);
                                  widget.onTahajjudDoneChanged
                                      ?.call(_tahajjudCompleted);
                                  _syncService.saveTaskStatus(
                                    taskKey: 'tahajjud',
                                    isDone: _tahajjudCompleted,
                                    level: 5,
                                  );
                                },
                                doneButtonKey:
                                    const Key('level5_tahajjud_done_button'),
                                completedBadgeKey:
                                    const Key('level5_tahajjud_completed_badge'),
                                completedLabelKey:
                                    const Key('level5_tahajjud_completed_label'),
                              ),
                              const SizedBox(height: 12),

                              // Darood directly below Tahajjud (matching Level 3).
                              LevelActionTaskCard(
                                key: const Key('level5_darood_card'),
                                leading: const TaskDaroodTasbihPainter(size: 52),
                                eyebrow: 'Darood',
                                eyebrowColor: const Color(0xFFFFDE8A),
                                title: 'Morning/Evening\nAzkar and 100 Durood',
                                isCompleted: _daroodCompleted,
                                doneButtonKey:
                                    const Key('level5_darood_done_button'),
                                completedBadgeKey:
                                    const Key('level5_darood_completed_badge'),
                                completedLabelKey:
                                    const Key('level5_darood_completed_label'),
                                onDoneTap: () {
                                  setState(
                                      () => _daroodCompleted = !_daroodCompleted);
                                  widget.onDaroodDoneChanged
                                      ?.call(_daroodCompleted);
                                  _syncService.saveTaskStatus(
                                    taskKey: 'darood',
                                    isDone: _daroodCompleted,
                                    level: 5,
                                  );
                                },
                              ),
                              const SizedBox(height: 12),

                              // Quran task ("Recite 1 page of Quran daily").
                              LevelActionTaskCard(
                                key: const Key('level5_quran_card'),
                                leading: const Task3QuranRehalPainter(size: 52),
                                eyebrow: 'Quran',
                                eyebrowColor: const Color(0xFFE0D6FF),
                                title: 'Recite 1 page\nof Quran daily',
                                isCompleted: _quranCompleted,
                                doneButtonKey:
                                    const Key('level5_quran_done_button'),
                                completedBadgeKey:
                                    const Key('level5_quran_completed_badge'),
                                completedLabelKey:
                                    const Key('level5_quran_completed_label'),
                                onDoneTap: () {
                                  setState(
                                      () => _quranCompleted = !_quranCompleted);
                                  widget.onQuranDoneChanged
                                      ?.call(_quranCompleted);
                                  _syncService.saveTaskStatus(
                                    taskKey: 'quran',
                                    isDone: _quranCompleted,
                                    level: 5,
                                  );
                                },
                              ),
                              const SizedBox(height: 12),

                              // 12 Sunnah Muakkadah (golden hero task in assets/5.png).
                              LevelActionTaskCard(
                                key: const Key('level5_sunnat_card'),
                                isHighlighted: true,
                                highlightTheme: LevelCardTheme.gold,
                                leading: const TaskSunnatSujoodPainter(size: 52),
                                eyebrow: 'Sunnah',
                                eyebrowColor: const Color(0xFFFFD878),
                                title: '12 Sunnah\nMuakkadah',
                                isCompleted: _sunnatCompleted,
                                doneButtonKey:
                                    const Key('level5_sunnat_done_button'),
                                completedBadgeKey:
                                    const Key('level5_sunnat_completed_badge'),
                                completedLabelKey:
                                    const Key('level5_sunnat_completed_label'),
                                onDoneTap: () {
                                  setState(
                                      () => _sunnatCompleted = !_sunnatCompleted);
                                  widget.onSunnatDoneChanged
                                      ?.call(_sunnatCompleted);
                                  _syncService.saveTaskStatus(
                                    taskKey: 'sunnat',
                                    isDone: _sunnatCompleted,
                                    level: 5,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const LevelQuoteFooter(
                          quote: '“Piety is the key to success.”',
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

class _Level5GlassIconButton extends StatelessWidget {
  const _Level5GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40,
        height: 40,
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
        child: Icon(icon, color: Colors.white, size: 19),
      ),
    );
  }
}

class _GoldArchMainCard extends StatelessWidget {
  const _GoldArchMainCard({
    required this.archRise,
    required this.child,
  });

  final double archRise;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ClipPath(
            clipper: Level2ArchCardClipper(archRise: archRise),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: CustomPaint(
                painter: Level2ArchCardPainter(
                  archRise: archRise,
                  theme: LevelCardTheme.gold,
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: Level2ArchCardPainter(
                archRise: archRise,
                theme: LevelCardTheme.gold,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
          child: child,
        ),
      ],
    );
  }
}

class _GoldDaysPill extends StatelessWidget {
  const _GoldDaysPill({required this.daysLabel});

  final String daysLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x00FFD27D),
                    Color(0xAAFFE49E),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xAA6B3A12),
                  Color(0xAA3A1C12),
                ],
              ),
              border: Border.all(
                color: const Color(0xBBFFD270),
                width: 1.1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55FFA826),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: Color(0xFFFFF4D6),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  daysLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xAAFFE49E),
                    Color(0x00FFD27D),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Level5PrayersSection extends StatelessWidget {
  const _Level5PrayersSection({required this.onPrayerTap});

  final ValueChanged<PrayerName> onPrayerTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x782D1848),
            Color(0x8C180B3B),
          ],
        ),
        border: Border.all(
          color: const Color(0x55FFD27D),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28FFA826),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            key: const Key('level5_task1_header'),
            onTap: () => onPrayerTap(PrayerName.fajr),
            behavior: HitTestBehavior.opaque,
            child: const Row(
              children: [
                GreenCheckBadge(size: 24),
                SizedBox(width: 10),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '5 Daily Prayers',
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'serif',
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrayerArchRow(
            keyPrefix: 'level5_prayer',
            onPrayerTap: onPrayerTap,
          ),
        ],
      ),
    );
  }
}
