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
import '../../levels/widgets/profile_dropdown_menu.dart';
import '../../partner/screens/partner_code_screen.dart';
import '../../progress/models/prayer_progress.dart';
import '../../progress/screens/progress_screen.dart';
import '../painters/level3_task_painters.dart';

/// Level 3: Tilawat screen using `assets/3.png` as the visual reference:
/// - **5 Daily Prayer Fields** (`Fajr`, `Zuhr`, `Asr`, `Maghrib`, `Isha`):
///   tapping any prayer opens the Level 1 Daily Task Form.
/// - **Tahajjud** directly below the 5 prayers matching Level 2's Tahajjud
///   style, with a **"Done"** button that switches to Level 2's green
///   completed/tick state.
/// - **Quran** (`Recite 1 page of Quran daily`) with a **"Done"** button that switches
///   to the same green completed/tick state.
/// - Optionally includes the **Darood** task when [includeDaroodTask] is true
///   (used by Level 4).
class NoorLevel3Screen extends StatefulWidget {
  const NoorLevel3Screen({
    super.key,
    this.includeDaroodTask = false,
    this.headerTitle = 'Level 3: Tilawat',
    this.cardTheme = LevelCardTheme.emerald,
    this.quote = '“Recitation brings peace to the soul.”',
    this.initialTahajjudCompleted = false,
    this.initialQuranCompleted = false,
    this.initialDaroodCompleted = false,
    this.onPrayerTap,
    this.onTahajjudDoneChanged,
    this.onQuranDoneChanged,
    this.onDaroodDoneChanged,
    this.onBackTap,
    this.onSettingsTap,
  });

  final bool includeDaroodTask;
  final String headerTitle;
  final LevelCardTheme cardTheme;
  final String quote;
  final bool initialTahajjudCompleted;
  final bool initialQuranCompleted;
  final bool initialDaroodCompleted;
  final ValueChanged<PrayerName>? onPrayerTap;
  final ValueChanged<bool>? onTahajjudDoneChanged;
  final ValueChanged<bool>? onQuranDoneChanged;
  final ValueChanged<bool>? onDaroodDoneChanged;
  final VoidCallback? onBackTap;
  final VoidCallback? onSettingsTap;

  @override
  State<NoorLevel3Screen> createState() => _NoorLevel3ScreenState();
}

class _NoorLevel3ScreenState extends State<NoorLevel3Screen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final Level2BackdropPainter _backdropPainter;
  final AuthService _authService = AuthService();
  final PrayerSyncService _syncService = PrayerSyncService();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<Map<String, dynamic>?>? _logSub;
  String? _activeUid;
  late bool _tahajjudCompleted;
  late bool _quranCompleted;
  late bool _daroodCompleted;

  int get _resolvedLevel => widget.includeDaroodTask ? 4 : 3;

  @override
  void initState() {
    super.initState();
    _tahajjudCompleted = widget.initialTahajjudCompleted;
    _quranCompleted = widget.initialQuranCompleted;
    _daroodCompleted = widget.initialDaroodCompleted;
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
          if (!widget.initialQuranCompleted) {
            _quranCompleted = (data['quran'] as bool?) ?? false;
          }
          if (!widget.initialDaroodCompleted) {
            _daroodCompleted = (data['darood'] as bool?) ?? false;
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

  void _toggleTahajjud() {
    setState(() => _tahajjudCompleted = !_tahajjudCompleted);
    widget.onTahajjudDoneChanged?.call(_tahajjudCompleted);
    _syncService.saveTaskStatus(
      taskKey: 'tahajjud',
      isDone: _tahajjudCompleted,
      level: _resolvedLevel,
    );
  }

  void _toggleQuran() {
    setState(() => _quranCompleted = !_quranCompleted);
    widget.onQuranDoneChanged?.call(_quranCompleted);
    _syncService.saveTaskStatus(
      taskKey: 'quran',
      isDone: _quranCompleted,
      level: _resolvedLevel,
    );
  }

  void _toggleDarood() {
    setState(() => _daroodCompleted = !_daroodCompleted);
    widget.onDaroodDoneChanged?.call(_daroodCompleted);
    _syncService.saveTaskStatus(
      taskKey: 'darood',
      isDone: _daroodCompleted,
      level: _resolvedLevel,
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
        key: const ValueKey('level_3_screen'),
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
                            _GlassIconButton(
                              key: const Key('level3_back_button'),
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: _handleBack,
                            ),
                            _GlassIconButton(
                              key: const Key('level3_settings_button'),
                              icon: Icons.settings_outlined,
                              onTap: _handleSettingsTap,
                            ),
                          ],
                        ),
                        SizedBox(height: cardTopGap),
                        _EmeraldArchMainCard(
                          archRise: archRise,
                          theme: widget.cardTheme,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: archRise * 0.34),
                              Icon(
                                Icons.calendar_month_rounded,
                                color: Colors.white,
                                size: 34,
                                shadows: [
                                  Shadow(
                                    color: widget.cardTheme == LevelCardTheme.gold
                                        ? const Color(0xAAFFD54F)
                                        : const Color(0xAA78FFA8),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.headerTitle,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: 'serif',
                                    color: Colors.white,
                                    fontSize: titleSize,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                    shadows: [
                                      Shadow(
                                        color: widget.cardTheme ==
                                                LevelCardTheme.gold
                                            ? const Color(0x88FFC107)
                                            : const Color(0x8842FF7A),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              _EmeraldDaysPill(
                                daysLabel: '30 Days',
                                theme: widget.cardTheme,
                              ),
                              const SizedBox(height: 16),

                              // 1. Five Daily Prayer Fields -> Level 1 Daily Task Form.
                              _Level3PrayersSection(
                                onPrayerTap: _openDailyPrayerForm,
                              ),
                              const SizedBox(height: 12),

                              // 2. Tahajjud directly below the 5 prayers (Level 2 style).
                              TahajjudTaskCard(
                                key: const Key('level3_tahajjud_card'),
                                ambientAnimation: _ambientController,
                                isCompleted: _tahajjudCompleted,
                                onDoneTap: _toggleTahajjud,
                                doneButtonKey:
                                    const Key('level3_tahajjud_done_button'),
                                completedBadgeKey:
                                    const Key('level3_tahajjud_completed_badge'),
                                completedLabelKey:
                                    const Key('level3_tahajjud_completed_label'),
                              ),
                              const SizedBox(height: 12),

                              // 3. Quran task ("Recite 1 page of Quran daily").
                              LevelActionTaskCard(
                                key: const Key('level3_quran_card'),
                                isHighlighted: true,
                                highlightTheme: widget.cardTheme,
                                leading: const Task3QuranRehalPainter(size: 52),
                                eyebrow: 'Quran',
                                eyebrowColor: widget.cardTheme ==
                                        LevelCardTheme.gold
                                    ? const Color(0xFFFFE082)
                                    : const Color(0xFF8CFFAE),
                                title: 'Recite 1 page\nof Quran daily',
                                isCompleted: _quranCompleted,
                                doneButtonKey:
                                    const Key('level3_quran_done_button'),
                                completedBadgeKey:
                                    const Key('level3_quran_completed_badge'),
                                completedLabelKey:
                                    const Key('level3_quran_completed_label'),
                                onDoneTap: _toggleQuran,
                              ),
                              if (widget.includeDaroodTask) ...[
                                const SizedBox(height: 12),

                                // 4. Darood task ("Morning/Evening Azkar and 100 Durood").
                                LevelActionTaskCard(
                                  key: const Key('level3_darood_card'),
                                  isHighlighted: widget.cardTheme ==
                                      LevelCardTheme.gold,
                                  highlightTheme: widget.cardTheme,
                                  leading:
                                      const TaskDaroodTasbihPainter(size: 52),
                                  eyebrow: 'Darood',
                                  eyebrowColor: const Color(0xFFFFDE8A),
                                  title: 'Morning/Evening\nAzkar and 100 Durood',
                                  isCompleted: _daroodCompleted,
                                  doneButtonKey:
                                      const Key('level3_darood_done_button'),
                                  completedBadgeKey: const Key(
                                      'level3_darood_completed_badge'),
                                  completedLabelKey: const Key(
                                      'level3_darood_completed_label'),
                                  onDoneTap: _toggleDarood,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        LevelQuoteFooter(
                          quote: widget.quote,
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

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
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

class _EmeraldArchMainCard extends StatelessWidget {
  const _EmeraldArchMainCard({
    required this.archRise,
    required this.theme,
    required this.child,
  });

  final double archRise;
  final LevelCardTheme theme;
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
                  theme: theme,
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
                theme: theme,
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

class _EmeraldDaysPill extends StatelessWidget {
  const _EmeraldDaysPill({
    required this.daysLabel,
    required this.theme,
  });

  final String daysLabel;
  final LevelCardTheme theme;

  @override
  Widget build(BuildContext context) {
    final isGold = theme == LevelCardTheme.gold;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isGold
                      ? const [Color(0x00FFD54F), Color(0x99FFE082)]
                      : const [Color(0x00A8FFCC), Color(0x99C8FFE0)],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isGold
                    ? const [Color(0xAA755010), Color(0xAA3D2608)]
                    : const [Color(0xAA165C3E), Color(0xAA0C3028)],
              ),
              border: Border.all(
                color: isGold
                    ? const Color(0xBBFFD54F)
                    : const Color(0xBB7EFFAA),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: isGold
                      ? const Color(0x55FFC107)
                      : const Color(0x5534F575),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  color: isGold
                      ? const Color(0xFFFFF4C2)
                      : const Color(0xFFE6FFF0),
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
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isGold
                      ? const [Color(0x99FFE082), Color(0x00FFD54F)]
                      : const [Color(0x99C8FFE0), Color(0x00A8FFCC)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Level3PrayersSection extends StatelessWidget {
  const _Level3PrayersSection({required this.onPrayerTap});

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
            Color(0x781A1754),
            Color(0x8C120B3B),
          ],
        ),
        border: Border.all(
          color: const Color(0x557EFFAA),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2834F575),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            key: const Key('level3_current_tasks_header'),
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
            keyPrefix: 'level3_prayer',
            onPrayerTap: onPrayerTap,
          ),
        ],
      ),
    );
  }
}
