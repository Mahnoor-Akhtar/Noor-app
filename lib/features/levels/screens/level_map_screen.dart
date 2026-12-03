import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import '../../../services/prayer_sync_service.dart';
import '../../../services/streak_logic_service.dart';
import '../../auth/screens/sign_in_screen.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../daily_prayer/screens/daily_prayer_screen.dart';
import '../../level2/screens/level2_screen.dart';
import '../../level3/screens/level3_screen.dart';
import '../../level4/screens/level4_screen.dart';
import '../../level5/screens/level5_screen.dart';
import '../../partner/screens/partner_code_screen.dart';
import '../../progress/screens/progress_screen.dart';
import '../painters/level_horizon_painter.dart';
import '../painters/level_map_ambient_painter.dart';
import '../painters/level_map_layout.dart';
import '../widgets/level_hud_bar.dart';
import '../widgets/level_node_widget.dart';
import '../widgets/profile_dropdown_menu.dart';
import 'milestone_level_screen.dart';

/// Noor 10-level Progression Map screen faithfully matching `Level.webp`.
///
/// - **Level 10** (the glowing purple & gold treasure chest) remains visible at
///   the upper cosmic horizon from the beginning, subtly growing closer as the
///   user scrolls upward.
/// - **Level 1** starts near the bottom, and **Levels 2–9** wind continuously
///   upward along the glowing S-path toward Level 10 with no visible scrollbar.
class NoorLevelMapScreen extends StatefulWidget {
  const NoorLevelMapScreen({
    super.key,
    this.userName = 'Rafiq',
    this.points = 125,
    this.activeLevel = 1,
    this.levelStars,
    this.onLevelTap,
    this.onChestTap,
    this.onProfileTap,
    this.onPointsTap,
    this.onSettingsTap,
  });

  final String userName;
  final int points;
  final int activeLevel;
  final Map<int, int>? levelStars;
  final ValueChanged<int>? onLevelTap;
  final VoidCallback? onChestTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onPointsTap;
  final VoidCallback? onSettingsTap;

  @override
  State<NoorLevelMapScreen> createState() => _NoorLevelMapScreenState();
}

class _NoorLevelMapScreenState extends State<NoorLevelMapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final ScrollController _scrollController;
  late final ValueNotifier<double> _proximityNotifier;
  final AuthService _authService = AuthService();
  final PrayerSyncService _syncService = PrayerSyncService();

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;
  StreamSubscription<Map<String, Map<String, dynamic>>>? _logsSub;
  late int _currentActiveLevel;
  late Map<int, int> _levelStars;
  late int _currentPoints;
  Map<String, Map<String, dynamic>> _userLogs = const {};

  bool _hasPositionedAtStart = false;
  double? _cachedHorizonHeight;
  double? _cachedBottomZoneHeight;
  int? _cachedActiveLevel;
  late LevelHorizonPainter _horizonPainter;
  late LevelMapAmbientPainter _ambientPainter;

  @override
  void initState() {
    super.initState();
    _currentActiveLevel = widget.activeLevel;
    _levelStars = widget.levelStars ?? const {};
    _currentPoints = Firebase.apps.isNotEmpty ? 0 : widget.points;
    _scrollController = ScrollController()..addListener(_handleScroll);
    _proximityNotifier = ValueNotifier<double>(0.0);
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _listenToLevelProgress();
  }

  void _listenToLevelProgress() {
    if (Firebase.apps.isEmpty || widget.levelStars != null) return;
    StreakLogicService().evaluateAndSyncProgress().then((result) {
      if (!mounted || result == null) return;
      if (result.didBreak && result.breakReason != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Streak reset to Level 1: ${result.breakReason}',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: const Color(0xFF7A1238),
              behavior: SnackBarBehavior.floating,
            ),
          );
      } else if (result.didAdvance) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Level ${result.currentLevel} unlocked! Keep going!',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: const Color(0xFF3E1478),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }).catchError((_) {});

    final uid = _authService.currentUser?.uid;
    if (uid != null) {
      _logsSub = _syncService.watchUserLogsByDate(uid).listen((logs) {
        if (!mounted) return;
        setState(() {
          _userLogs = logs;
          _currentPoints = _computeTotalPoints(logs, _levelStars);
        });
      }, onError: (_, _) {});
    }

    _userSub = _authService.watchMyUserDoc()?.listen((snap) {
      final data = snap.data();
      if (!mounted || data == null) return;

      final rawLevel = data['currentLevel'];
      final nextLevel = rawLevel is int ? rawLevel.clamp(1, 20) : _currentActiveLevel;

      final rawStars = data['levelStars'];
      final parsedStars = <int, int>{};
      if (rawStars is Map) {
        rawStars.forEach((key, value) {
          final lvl = int.tryParse(key.toString());
          if (lvl != null && value is int) {
            parsedStars[lvl] = value.clamp(0, 3);
          }
        });
      }

      setState(() {
        _currentActiveLevel = nextLevel;
        _levelStars = parsedStars;
        _currentPoints = _computeTotalPoints(_userLogs, parsedStars);
      });
    }, onError: (_, _) {});
  }

  int _computeTotalPoints(
    Map<String, Map<String, dynamic>> logs,
    Map<int, int> stars,
  ) {
    var total = 0;
    for (final day in logs.values) {
      for (final key in const ['fajr', 'zuhr', 'asr', 'maghrib', 'isha']) {
        final status = day[key] as String?;
        if (status == 'on_time') {
          total += 10;
        } else if (status == 'late') {
          total += 5;
        }
      }
      for (final taskKey in const [
        'tahajjud',
        'quran',
        'darood',
        'sunnat',
        'bedtime',
        'charity',
        'fasting',
        'fast',
        'awwabin',
      ]) {
        if (day[taskKey] == true) {
          total += 10;
        }
      }
    }
    for (final starCount in stars.values) {
      total += starCount * 50;
    }
    return total;
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) {
      _proximityNotifier.value = 1.0;
      return;
    }
    final fraction = 1.0 - (_scrollController.offset / maxExtent);
    _proximityNotifier.value = fraction.clamp(0.0, 1.0);
  }

  void _syncPainters(double horizonHeight, double bottomZoneHeight) {
    if (_cachedHorizonHeight == horizonHeight &&
        _cachedBottomZoneHeight == bottomZoneHeight &&
        _cachedActiveLevel == _currentActiveLevel) {
      return;
    }
    _cachedHorizonHeight = horizonHeight;
    _cachedBottomZoneHeight = bottomZoneHeight;
    _cachedActiveLevel = _currentActiveLevel;
    _horizonPainter = LevelHorizonPainter(
      horizonHeight: horizonHeight,
      ambientAnimation: _ambientController,
      proximityListenable: _proximityNotifier,
    );
    _ambientPainter = LevelMapAmbientPainter(
      activeLevel: _currentActiveLevel,
      bottomZoneHeight: bottomZoneHeight,
      ambientAnimation: _ambientController,
    );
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
    _userSub?.cancel();
    _logsSub?.cancel();
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _proximityNotifier.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _scrollToBottomOnce() {
    if (_hasPositionedAtStart) return;
    _hasPositionedAtStart = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        _proximityNotifier.value = 0.0;
      }
    });
  }

  void _handleLevelTap(int level) {
    if (widget.onLevelTap != null) {
      widget.onLevelTap!(level);
      return;
    }
    if (Firebase.apps.isNotEmpty && level > _currentActiveLevel) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Level $level is locked. Complete Level $_currentActiveLevel first!',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF3E1478),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) => switch (level) {
          2 => const NoorLevel2Screen(),
          3 => const NoorLevel3Screen(),
          4 => const NoorLevel4Screen(),
          5 => const NoorLevel5Screen(),
          >= 6 && <= 10 => NoorMilestoneLevelScreen(level: level),
          _ => NoorDailyPrayerScreen(level: level),
        },
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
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
      onSignOutTap: _handleSignOut,
    );
  }

  Future<void> _handleSignOut() async {
    try {
      await AuthService().signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (_, _, _) => const NoorSignInScreen(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
        (route) => false,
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
        backgroundColor: const Color(0xFF060015),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final viewportW = constraints.maxWidth;
            final viewportH = constraints.maxHeight;
            final horizonHeight = LevelMapLayout.computeHorizonHeight(
              viewportW,
              viewportH,
            );
            final trackTop = horizonHeight * 0.86;
            final bottomZoneHeight = LevelMapLayout.computeBottomZoneHeight(
              viewportW,
            );
            final trackHeight = LevelMapLayout.computeScrollTrackHeight(
              viewportWidth: viewportW,
              viewportHeight: viewportH,
              horizonHeight: horizonHeight,
            );
            final trackSize = Size(viewportW, trackHeight);
            final layout = LevelMapLayout.fromSize(
              trackSize,
              bottomZoneHeight: bottomZoneHeight,
            );

            _syncPainters(horizonHeight, bottomZoneHeight);
            _scrollToBottomOnce();

            final chestHitWidth = math.min(viewportW * 0.34, 150.0);
            final chestHitTop = horizonHeight * 0.38;
            final chestHitHeight = horizonHeight * 0.58;

            return DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF1A043D),
                    Color(0xFF0E0126),
                    Color(0xFF09001A),
                    Color(0xFF060015),
                  ],
                  stops: [0.0, 0.22, 0.65, 1.0],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Scrollable progression track for Levels 1–9 with
                  // completely hidden scrollbar and soft upper horizon feather.
                  Positioned(
                    top: trackTop,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00FFFFFF),
                          Color(0xFFFFFFFF),
                          Color(0xFFFFFFFF),
                        ],
                        stops: [0.0, 0.06, 1.0],
                      ).createShader(bounds),
                      blendMode: BlendMode.dstIn,
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          scrollbars: false,
                        ),
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          child: SizedBox(
                            width: viewportW,
                            height: trackHeight,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                RepaintBoundary(
                                  child: CustomPaint(
                                    painter: _ambientPainter,
                                    willChange: true,
                                  ),
                                ),
                                for (final node in layout.nodes)
                                  Positioned(
                                    left:
                                        node.center.dx - (node.radius * 1.45),
                                    top: node.center.dy - node.radius,
                                    child: LevelNodeWidget(
                                      level: node.level,
                                      radius: node.radius,
                                      isActive:
                                          node.level == _currentActiveLevel,
                                      isUnlocked:
                                          node.level <= _currentActiveLevel,
                                      stars: _levelStars[node.level] ?? 0,
                                      pulseAnimation: _ambientController,
                                      onTap: () => _handleLevelTap(node.level),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Persistent upper cosmic horizon: Mosque, hanging lanterns,
                  // light rays, and the Level 10 Treasure Chest always visible.
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: horizonHeight + 16,
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _horizonPainter,
                          willChange: true,
                        ),
                      ),
                    ),
                  ),

                  // Level 10 Treasure Chest tap target (no label overlay).
                  Positioned(
                    left: viewportW * 0.5 - chestHitWidth * 0.5,
                    top: chestHitTop,
                    width: chestHitWidth,
                    height: chestHitHeight,
                    child: GestureDetector(
                      onTap: () {
                        if (widget.onLevelTap != null ||
                            widget.onChestTap != null) {
                          widget.onLevelTap?.call(10);
                          widget.onChestTap?.call();
                        } else {
                          _handleLevelTap(10);
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: const SizedBox.expand(),
                    ),
                  ),

                  // Floating top HUD bar (left Settings, right 125 + Avatar).
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: LevelHudBar(
                        points: _currentPoints,
                        onProfileTap: widget.onProfileTap,
                        onPointsTap: widget.onPointsTap,
                        onSettingsTap: _handleSettingsTap,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
