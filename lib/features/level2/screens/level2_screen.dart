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
import '../../levels/widgets/profile_dropdown_menu.dart';
import '../../partner/screens/partner_code_screen.dart';
import '../../progress/screens/progress_screen.dart';
import '../painters/level2_backdrop_painter.dart';
import '../painters/level2_card_painters.dart';
import '../widgets/level_task_widgets.dart';

/// Level 2: Istiqamat screen faithfully recreating `assets/2.png`.
///
/// - Tapping **"Current Tasks"** opens the Level 1 Daily Task Form
///   ([NoorDailyPrayerScreen] with `level: 1`).
/// - In the **Tahajjud** task, the **"Done"** button transitions into a pressed
///   emerald-green completed state and visually marks Tahajjud as completed.
class NoorLevel2Screen extends StatefulWidget {
  const NoorLevel2Screen({
    super.key,
    this.initialTahajjudCompleted = false,
    this.onCurrentTasksTap,
    this.onTahajjudDoneChanged,
    this.onBackTap,
    this.onSettingsTap,
  });

  final bool initialTahajjudCompleted;
  final VoidCallback? onCurrentTasksTap;
  final ValueChanged<bool>? onTahajjudDoneChanged;
  final VoidCallback? onBackTap;
  final VoidCallback? onSettingsTap;

  @override
  State<NoorLevel2Screen> createState() => _NoorLevel2ScreenState();
}

class _NoorLevel2ScreenState extends State<NoorLevel2Screen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final Level2BackdropPainter _backdropPainter;
  final AuthService _authService = AuthService();
  final PrayerSyncService _syncService = PrayerSyncService();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<Map<String, dynamic>?>? _logSub;
  String? _activeUid;
  late bool _tahajjudCompleted;

  @override
  void initState() {
    super.initState();
    _tahajjudCompleted = widget.initialTahajjudCompleted;
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _backdropPainter = Level2BackdropPainter(
      ambientAnimation: _ambientController,
    );
    _startSync();
  }

  void _startSync() {
    if (Firebase.apps.isEmpty || widget.initialTahajjudCompleted) return;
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
        final val = (data['tahajjud'] as bool?) ?? false;
        if (val != _tahajjudCompleted) {
          setState(() => _tahajjudCompleted = val);
        }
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

  void _handleCurrentTasksTap() {
    if (widget.onCurrentTasksTap != null) {
      widget.onCurrentTasksTap!();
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

  void _handleTahajjudDoneTap() {
    setState(() {
      _tahajjudCompleted = !_tahajjudCompleted;
    });
    widget.onTahajjudDoneChanged?.call(_tahajjudCompleted);
    _syncService.saveTaskStatus(
      taskKey: 'tahajjud',
      isDone: _tahajjudCompleted,
      level: 2,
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
        key: const ValueKey('level_2_screen'),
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
                final cardTopGap = (h * 0.125).clamp(58.0, 126.0);
                final titleSize = (w * 0.062).clamp(20.0, 25.5);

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
                      safeBottom + math.max(h * 0.085, 56.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _CircularGlassIconButton(
                              key: const Key('level2_back_button'),
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: _handleBack,
                            ),
                            _CircularGlassIconButton(
                              key: const Key('level2_settings_button'),
                              icon: Icons.settings_outlined,
                              onTap: _handleSettingsTap,
                            ),
                          ],
                        ),
                        SizedBox(height: cardTopGap),
                        _MainArchGlassCard(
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
                                    color: Color(0xAA7ADFFF),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Level 2: Istiqamat',
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: titleSize,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                    shadows: const [
                                      Shadow(
                                        color: Color(0x8860D2FF),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const _DaysSubHeaderPill(daysLabel: '21 Days'),
                              const SizedBox(height: 16),
                              _CurrentTasksSection(
                                onTap: _handleCurrentTasksTap,
                              ),
                              const SizedBox(height: 14),
                              _NewTaskTahajjudSection(
                                ambientAnimation: _ambientController,
                                isCompleted: _tahajjudCompleted,
                                onDoneTap: _handleTahajjudDoneTap,
                              ),
                            ],
                          ),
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

class _CircularGlassIconButton extends StatelessWidget {
  const _CircularGlassIconButton({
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
        child: Icon(
          icon,
          color: Colors.white,
          size: 19,
        ),
      ),
    );
  }
}

class _MainArchGlassCard extends StatelessWidget {
  const _MainArchGlassCard({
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
                painter: Level2ArchCardPainter(archRise: archRise),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: Level2ArchCardPainter(archRise: archRise),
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

class _DaysSubHeaderPill extends StatelessWidget {
  const _DaysSubHeaderPill({required this.daysLabel});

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
                    Color(0x00A8E4FF),
                    Color(0x99C8EEFF),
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
                  Color(0xAA1F3A7A),
                  Color(0xAA15184C),
                ],
              ),
              border: Border.all(
                color: const Color(0x997ED8FF),
                width: 1.0,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4442C4FF),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: Color(0xFFE6F4FF),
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
                    Color(0x99C8EEFF),
                    Color(0x00A8E4FF),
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

class _CurrentTasksSection extends StatelessWidget {
  const _CurrentTasksSection({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('level2_current_tasks_card'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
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
            color: const Color(0x558EB8FF),
            width: 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2840A0FF),
              blurRadius: 14,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                GreenCheckBadge(size: 24),
                SizedBox(width: 10),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Current Tasks',
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'serif',
                        color: Colors.white,
                        fontSize: 19.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const PrayerArchRow(keyPrefix: 'level2_prayer'),
          ],
        ),
      ),
    );
  }
}

class _NewTaskTahajjudSection extends StatelessWidget {
  const _NewTaskTahajjudSection({
    required this.ambientAnimation,
    required this.isCompleted,
    required this.onDoneTap,
  });

  final Animation<double> ambientAnimation;
  final bool isCompleted;
  final VoidCallback onDoneTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 14),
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
          color: const Color(0x558EB8FF),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2840A0FF),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CustomPaint(painter: GoldStarIconPainter()),
              ),
              SizedBox(width: 10),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'New Task',
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'serif',
                      color: Colors.white,
                      fontSize: 19.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TahajjudTaskCard(
            ambientAnimation: ambientAnimation,
            isCompleted: isCompleted,
            onDoneTap: onDoneTap,
            doneButtonKey: const Key('tahajjud_done_button'),
            completedBadgeKey: const Key('tahajjud_completed_badge'),
            completedLabelKey: const Key('tahajjud_completed_label'),
          ),
        ],
      ),
    );
  }
}
