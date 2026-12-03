import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import '../../../services/prayer_sync_service.dart';
import '../../auth/widgets/cosmic_glass_card.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../models/prayer_progress.dart';
import '../painters/prayer_icons_painter.dart';
import '../painters/progress_backdrop_painter.dart';
import '../widgets/prayer_progress_card.dart';

/// Dedicated daily Progress screen matching `Progress.png`:
/// cosmic night sky, centered glowing crescent moon, illuminated mosque,
/// billowing purple clouds, `Today's Progress` header, interactive `My Progress`
/// card, `Partner's Progress` card, and the bottom Quranic quote card.
class NoorProgressScreen extends StatefulWidget {
  const NoorProgressScreen({
    super.key,
    this.initialMyProgress,
    this.partnerProgress,
    this.onMyPrayerChanged,
    this.onCalendarTap,
    this.onBackTap,
  });

  final DailyPrayerProgress? initialMyProgress;
  final DailyPrayerProgress? partnerProgress;
  final void Function(PrayerName prayer, PrayerStatus status)? onMyPrayerChanged;
  final VoidCallback? onCalendarTap;
  final VoidCallback? onBackTap;

  @override
  State<NoorProgressScreen> createState() => _NoorProgressScreenState();
}

class _NoorProgressScreenState extends State<NoorProgressScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final ProgressBackdropPainter _backdropPainter;
  final AuthService _authService = AuthService();
  final PrayerSyncService _syncService = PrayerSyncService();

  late DailyPrayerProgress _myProgress;
  DailyPrayerProgress? _livePartnerProgress;
  String _partnerTitle = "Partner's Progress";

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DailyPrayerProgress>? _mySub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;
  StreamSubscription<DailyPrayerProgress>? _partnerSub;
  String? _activePartnerUid;
  String? _activeUid;

  bool get _hasFirebase => Firebase.apps.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _myProgress = widget.initialMyProgress ??
        (_hasFirebase
            ? DailyPrayerProgress.allPending()
            : DailyPrayerProgress.allOnTime());
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _backdropPainter = ProgressBackdropPainter(
      ambientAnimation: _ambientController,
    );
    _startFirestoreStreams();
  }

  void _startFirestoreStreams() {
    if (!_hasFirebase) return;
    _authSub = _authService.authStateChanges.listen((user) {
      if (user == null) {
        _activeUid = null;
        _mySub?.cancel();
        _userSub?.cancel();
        _partnerSub?.cancel();
        return;
      }
      if (_activeUid == user.uid) return;
      _activeUid = user.uid;
      _attachUserStreams(user.uid);
    });
  }

  void _attachUserStreams(String uid) {
    if (widget.initialMyProgress == null) {
      _mySub?.cancel();
      _mySub = _syncService.watchTodayProgress(uid).listen((liveProgress) {
        if (!mounted) return;
        setState(() => _myProgress = liveProgress);
      }, onError: (_, _) {});
    }

    if (widget.partnerProgress == null) {
      _userSub?.cancel();
      _userSub = _authService.watchMyUserDoc()?.listen((userSnap) async {
        final partnerUid = userSnap.data()?['partnerUid'] as String?;
        if (partnerUid == null || partnerUid.isEmpty) {
          await _partnerSub?.cancel();
          _partnerSub = null;
          _activePartnerUid = null;
          if (!mounted) return;
          setState(() {
            _partnerTitle = "Partner's Progress (Not Paired)";
            _livePartnerProgress = PrayerSyncService.progressFromMap(null);
          });
          return;
        }

        if (_activePartnerUid == partnerUid) return;
        _activePartnerUid = partnerUid;

        final partnerProfile = await _authService.getUserProfile(partnerUid);
        final partnerName = (partnerProfile?['name'] as String?)?.trim();
        if (mounted && partnerName != null && partnerName.isNotEmpty) {
          setState(() => _partnerTitle = "$partnerName's Progress");
        } else if (mounted) {
          setState(() => _partnerTitle = "Partner's Progress");
        }

        await _partnerSub?.cancel();
        _partnerSub = _syncService
            .watchTodayProgress(partnerUid)
            .listen((partnerProgress) {
          if (!mounted) return;
          setState(() => _livePartnerProgress = partnerProgress);
        }, onError: (_, _) {});
      }, onError: (_, _) {});
    }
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
    _mySub?.cancel();
    _userSub?.cancel();
    _partnerSub?.cancel();
    _ambientController.dispose();
    super.dispose();
  }

  void _cycleMyPrayer(PrayerName prayer) {
    final next = _myProgress.statusOf(prayer).next();
    setState(() {
      _myProgress = _myProgress.withStatus(prayer, next);
    });
    widget.onMyPrayerChanged?.call(prayer, next);
    _syncService.saveMyTodayProgress(progress: _myProgress);
  }

  @override
  Widget build(BuildContext context) {
    final partner = widget.partnerProgress ??
        _livePartnerProgress ??
        (_hasFirebase
            ? DailyPrayerProgress.allPending()
            : DailyPrayerProgress.partnerSample());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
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
                final topGap = math.max(h * 0.288, 198.0);
                final horizontalMargin = math.max(w * 0.038, (w - 460) * 0.5);
                final cardGap = (h * 0.018).clamp(12.0, 18.0);

                return ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false,
                  ),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.only(
                      left: horizontalMargin,
                      right: horizontalMargin,
                      top: topGap,
                      bottom: math.max(h * 0.038, 22.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PrayerProgressCard(
                          title: 'My Progress',
                          headerIcon: Icons.person,
                          progress: _myProgress,
                          onPrayerTap: _cycleMyPrayer,
                        ),
                        SizedBox(height: cardGap),
                        PrayerProgressCard(
                          title: _partnerTitle,
                          headerIcon: Icons.group,
                          progress: partner,
                        ),
                        SizedBox(height: cardGap),
                        const _QuranQuoteCard(),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: _ProgressTopBar(
                  onBackTap: () {
                    if (widget.onBackTap != null) {
                      widget.onBackTap!();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
                  onCalendarTap: () {
                    if (widget.onCalendarTap != null) {
                      widget.onCalendarTap!();
                    } else {
                      Navigator.of(context).push(
                        PageRouteBuilder<void>(
                          transitionDuration: const Duration(milliseconds: 380),
                          pageBuilder: (_, _, _) => const NoorCalendarScreen(),
                          transitionsBuilder: (_, animation, _, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressTopBar extends StatelessWidget {
  const _ProgressTopBar({
    required this.onBackTap,
    this.onCalendarTap,
  });

  final VoidCallback onBackTap;
  final VoidCallback? onCalendarTap;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final titleSize = (screenW * 0.072).clamp(22.0, 29.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GlassCircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: onBackTap,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "Today's Progress",
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: titleSize,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                        shadows: const [
                          Shadow(
                            color: Color(0x66D68BFF),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0x00FFFFFF), Color(0x66E4C8FF)],
                            ),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: SizedBox(
                          width: 12,
                          height: 12,
                          child: CustomPaint(painter: _StarDividerPainter()),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0x66E4C8FF), Color(0x00FFFFFF)],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          _GlassCircleButton(
            icon: Icons.event_available_rounded,
            onTap: onCalendarTap ?? () {},
          ),
        ],
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x8043147A),
            Color(0x70240848),
          ],
        ),
        border: Border.all(
          color: const Color(0x88E6C8FF),
          width: 1.15,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x778C28F2),
            blurRadius: 16,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          splashColor: const Color(0x33FFFFFF),
          child: Center(
            child: Icon(
              icon,
              color: Colors.white,
              size: 19,
            ),
          ),
        ),
      ),
    );
  }
}

class _StarDividerPainter extends CustomPainter {
  const _StarDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = size.width * 0.5;
    final cw = r * 0.22;

    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx + cw, cy - cw, cx + r, cy)
      ..quadraticBezierTo(cx + cw, cy + cw, cx, cy + r)
      ..quadraticBezierTo(cx - cw, cy + cw, cx - r, cy)
      ..quadraticBezierTo(cx - cw, cy - cw, cx, cy - r)
      ..close();

    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.15,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0xAADF8EFF),
    );
    canvas.drawPath(path, Paint()..color = const Color(0xFFF6E6FF));
  }

  @override
  bool shouldRepaint(covariant _StarDividerPainter oldDelegate) => false;
}

class _QuranQuoteCard extends StatelessWidget {
  const _QuranQuoteCard();

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final quoteFontSize = (screenW * 0.041).clamp(13.5, 16.5);

    return CosmicGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          const SizedBox(
            width: 72,
            height: 60,
            child: CustomPaint(painter: OpenQuranRehalPainter()),
          ),
          const SizedBox(width: 10),
          Container(
            width: 1,
            height: 68,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x00FFFFFF),
                  Color(0x66E4C8FF),
                  Color(0x00FFFFFF),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '“And cooperate in righteousness\nand piety...”',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontStyle: FontStyle.italic,
                    fontSize: quoteFontSize,
                    height: 1.32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "— Al-Ma'idah: 2",
                  style: TextStyle(
                    color: Color(0xD8DFD2F2),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
