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
import '../../partner/screens/partner_code_screen.dart';
import '../../progress/models/prayer_progress.dart';
import '../../progress/screens/progress_screen.dart';
import '../models/level_data.dart';
import '../painters/milestone_task_icons.dart';
import '../widgets/profile_dropdown_menu.dart';

class _MilestoneTaskSpec {
  const _MilestoneTaskSpec({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.icon,
    this.isHighlighted = false,
  });

  final String id;
  final String eyebrow;
  final String title;
  final Widget icon;
  final bool isHighlighted;
}

/// Shared cosmic glassmorphism screen for Levels 6–10 using [kGameLevels]
/// metadata, cumulative daily tasks, Level 2-style Tahajjud card, and Done ->
/// green completed/tick state on every non-prayer task.
class NoorMilestoneLevelScreen extends StatefulWidget {
  const NoorMilestoneLevelScreen({
    super.key,
    required this.level,
    this.onPrayerTap,
    this.onTaskDoneChanged,
    this.onBackTap,
    this.onSettingsTap,
  });

  final int level;
  final ValueChanged<PrayerName>? onPrayerTap;
  final void Function(String taskId, bool isDone)? onTaskDoneChanged;
  final VoidCallback? onBackTap;
  final VoidCallback? onSettingsTap;

  @override
  State<NoorMilestoneLevelScreen> createState() =>
      _NoorMilestoneLevelScreenState();
}

class _NoorMilestoneLevelScreenState extends State<NoorMilestoneLevelScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final Level2BackdropPainter _backdropPainter;
  final AuthService _authService = AuthService();
  final PrayerSyncService _syncService = PrayerSyncService();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<Map<String, dynamic>?>? _logSub;
  String? _activeUid;
  late final LevelDefinition _definition;
  late final List<_MilestoneTaskSpec> _tasks;
  final Set<String> _completedTasks = <String>{};

  @override
  void initState() {
    super.initState();
    _definition = levelDefinitionFor(widget.level);
    _tasks = _buildTasksForLevel(widget.level);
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
        final next = <String>{};
        for (final task in _tasks) {
          if ((data[task.id] as bool?) == true) {
            next.add(task.id);
          }
        }
        setState(() {
          _completedTasks
            ..clear()
            ..addAll(next);
        });
      }, onError: (_, _) {});
    });
  }

  List<_MilestoneTaskSpec> _buildTasksForLevel(int level) {
    final darood = _MilestoneTaskSpec(
      id: 'darood',
      eyebrow: 'Azkar & Durood',
      title: 'Morning/Evening Azkar\nand 100 Durood',
      icon: const TaskDaroodTasbihPainter(size: 52),
    );
    final quran1 = _MilestoneTaskSpec(
      id: 'quran',
      eyebrow: 'Quran',
      title: 'Recite 1 page\nof Quran daily',
      icon: const Task3QuranRehalPainter(size: 52),
    );
    final quran2 = _MilestoneTaskSpec(
      id: 'quran',
      eyebrow: 'Quran Upgrade',
      title: '2 pages daily +\n5 mins translation',
      icon: const Task3QuranRehalPainter(size: 52),
      isHighlighted: level == 7,
    );
    final quran5 = _MilestoneTaskSpec(
      id: 'quran',
      eyebrow: 'Quran Upgrade',
      title: 'Recite 5 pages\nof Quran daily',
      icon: const Task3QuranRehalPainter(size: 52),
      isHighlighted: true,
    );
    final sunnah = _MilestoneTaskSpec(
      id: 'sunnat',
      eyebrow: 'Sunnah',
      title: '12 Sunnah\nMuakkadah',
      icon: const TaskSunnatSujoodPainter(size: 52),
    );
    final bedtime = _MilestoneTaskSpec(
      id: 'bedtime',
      eyebrow: 'Bedtime Azkar',
      title: 'Surah Mulk and bedtime\nAzkar before sleeping',
      icon: const BedtimeCrescentBookIcon(size: 52),
      isHighlighted: level == 6,
    );
    final charity = _MilestoneTaskSpec(
      id: 'charity',
      eyebrow: 'Charity',
      title: 'Give daily hidden\ncharity (anything)',
      icon: const CharityHandCoinIcon(size: 52),
      isHighlighted: level == 8,
    );
    final fasting = _MilestoneTaskSpec(
      id: 'fasting',
      eyebrow: 'Fasting',
      title: 'Fast on Mondays\nand Thursdays',
      icon: const FastingCrescentSunIcon(size: 52),
      isHighlighted: level == 9,
    );
    final awwabin = _MilestoneTaskSpec(
      id: 'awwabin',
      eyebrow: 'Awwabin',
      title: '6 Rakat Awwabin\nafter Maghrib',
      icon: const AwwabinLanternIcon(size: 52),
      isHighlighted: true,
    );

    return switch (level) {
      6 => [darood, quran1, sunnah, bedtime],
      7 => [darood, sunnah, bedtime, quran2],
      8 => [darood, quran2, sunnah, bedtime, charity],
      9 => [darood, quran2, sunnah, bedtime, charity, fasting],
      10 => [darood, sunnah, bedtime, charity, fasting, awwabin, quran5],
      _ => [darood, quran1, sunnah],
    };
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

  void _toggleTask(String taskId) {
    final nextDone = !_completedTasks.contains(taskId);
    setState(() {
      if (nextDone) {
        _completedTasks.add(taskId);
      } else {
        _completedTasks.remove(taskId);
      }
    });
    widget.onTaskDoneChanged?.call(taskId, nextDone);
    _syncService.saveTaskStatus(
      taskKey: taskId,
      isDone: nextDone,
      level: widget.level,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lv = _definition.level;
    final accent = _definition.color;
    final brightAccent = Color.lerp(accent, Colors.white, 0.42)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        key: ValueKey('level_${lv}_screen'),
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
                final titleSize = (w * 0.060).clamp(19.0, 24.5);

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
                            _MilestoneGlassButton(
                              key: Key('level${lv}_back_button'),
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: _handleBack,
                            ),
                            _MilestoneGlassButton(
                              key: Key('level${lv}_settings_button'),
                              icon: Icons.settings_outlined,
                              onTap: _handleSettingsTap,
                            ),
                          ],
                        ),
                        SizedBox(height: cardTopGap),
                        _AccentArchMainCard(
                          archRise: archRise,
                          accentColor: accent,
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
                                    color: brightAccent.withValues(alpha: 0.72),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Level $lv: ${_definition.name}',
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: 'serif',
                                    color: Colors.white,
                                    fontSize: titleSize,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                    shadows: [
                                      Shadow(
                                        color: accent.withValues(alpha: 0.55),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              _AccentDaysPill(
                                daysLabel: '${_definition.days} Days',
                                accentColor: accent,
                              ),
                              const SizedBox(height: 16),

                              // 5 Daily Prayer Fields -> Level 1 Daily Task Form.
                              _MilestonePrayersSection(
                                level: lv,
                                accentColor: accent,
                                onPrayerTap: _openDailyPrayerForm,
                              ),
                              const SizedBox(height: 12),

                              // Tahajjud directly below the 5 prayers (Level 2 style).
                              TahajjudTaskCard(
                                key: Key('level${lv}_tahajjud_card'),
                                ambientAnimation: _ambientController,
                                isCompleted: _completedTasks.contains('tahajjud'),
                                onDoneTap: () => _toggleTask('tahajjud'),
                                doneButtonKey:
                                    Key('level${lv}_tahajjud_done_button'),
                                completedBadgeKey:
                                    Key('level${lv}_tahajjud_completed_badge'),
                                completedLabelKey:
                                    Key('level${lv}_tahajjud_completed_label'),
                              ),

                              // Cumulative level tasks with Done buttons.
                              for (final task in _tasks) ...[
                                const SizedBox(height: 12),
                                LevelActionTaskCard(
                                  key: Key('level${lv}_${task.id}_card'),
                                  isHighlighted: task.isHighlighted,
                                  customHighlightColor:
                                      task.isHighlighted ? accent : null,
                                  leading: task.icon,
                                  eyebrow: task.eyebrow,
                                  eyebrowColor: task.isHighlighted
                                      ? brightAccent
                                      : const Color(0xFFE0D6FF),
                                  title: task.title,
                                  isCompleted:
                                      _completedTasks.contains(task.id),
                                  doneButtonKey:
                                      Key('level${lv}_${task.id}_done_button'),
                                  completedBadgeKey: Key(
                                      'level${lv}_${task.id}_completed_badge'),
                                  completedLabelKey: Key(
                                      'level${lv}_${task.id}_completed_label'),
                                  onDoneTap: () => _toggleTask(task.id),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        LevelQuoteFooter(quote: _definition.quote),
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

class _MilestoneGlassButton extends StatelessWidget {
  const _MilestoneGlassButton({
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

class _AccentArchMainCard extends StatelessWidget {
  const _AccentArchMainCard({
    required this.archRise,
    required this.accentColor,
    required this.child,
  });

  final double archRise;
  final Color accentColor;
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
                  accentColor: accentColor,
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
                accentColor: accentColor,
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

class _AccentDaysPill extends StatelessWidget {
  const _AccentDaysPill({
    required this.daysLabel,
    required this.accentColor,
  });

  final String daysLabel;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final lightAccent = Color.lerp(accentColor, Colors.white, 0.48)!;
    final darkTop = Color.lerp(const Color(0xFF141145), accentColor, 0.35)!;
    final darkBot = Color.lerp(const Color(0xFF0E092C), accentColor, 0.22)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    lightAccent.withValues(alpha: 0.0),
                    lightAccent.withValues(alpha: 0.65),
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
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  darkTop.withValues(alpha: 0.72),
                  darkBot.withValues(alpha: 0.78),
                ],
              ),
              border: Border.all(
                color: lightAccent.withValues(alpha: 0.75),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: Colors.white,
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
                  colors: [
                    lightAccent.withValues(alpha: 0.65),
                    lightAccent.withValues(alpha: 0.0),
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

class _MilestonePrayersSection extends StatelessWidget {
  const _MilestonePrayersSection({
    required this.level,
    required this.accentColor,
    required this.onPrayerTap,
  });

  final int level;
  final Color accentColor;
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
            Color(0x781E1750),
            Color(0x8C140B3B),
          ],
        ),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.38),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.16),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            key: Key('level${level}_task1_header'),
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
            keyPrefix: 'level${level}_prayer',
            onPrayerTap: onPrayerTap,
          ),
        ],
      ),
    );
  }
}
