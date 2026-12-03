import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'painters/cosmic_background_painter.dart';
import 'painters/cosmic_waves_painter.dart';
import 'painters/glowing_orb_painter.dart';
import 'painters/interlocking_crescents_painter.dart';
import 'painters/starfield_painter.dart';

/// Animated 3-second cosmic splash screen for Noor, faithfully recreating
/// `Splash.png` with layered GPU-friendly CustomPainters.
class NoorSplashScreen extends StatefulWidget {
  const NoorSplashScreen({
    super.key,
    this.onCompleted,
  });

  /// Optional callback invoked once the 3-second splash animation completes.
  final VoidCallback? onCompleted;

  @override
  State<NoorSplashScreen> createState() => _NoorSplashScreenState();
}

class _NoorSplashScreenState extends State<NoorSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _splashController;

  late final CosmicBackgroundPainter _backgroundPainter;
  late final CosmicWavesPainter _wavesPainter;
  late final StarfieldPainter _starfieldPainter;
  late final GlowingOrbPainter _orbPainter;
  late final InterlockingCrescentsPainter _crescentsPainter;

  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();

    _splashController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          widget.onCompleted?.call();
        }
      });

    _backgroundPainter = const CosmicBackgroundPainter();
    _wavesPainter = CosmicWavesPainter(repaint: _splashController);
    _starfieldPainter = StarfieldPainter(repaint: _splashController);
    _orbPainter = GlowingOrbPainter(repaint: _splashController);
    _crescentsPainter = InterlockingCrescentsPainter(
      splashAnimation: _splashController,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _splashController.value = 1.0;
    } else if (!_hasStarted) {
      _hasStarted = true;
      _splashController.forward();
    }
  }

  @override
  void dispose() {
    _splashController.dispose();
    super.dispose();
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
        backgroundColor: const Color(0xFF09001A),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1: Static deep purple sky, top light beam, and scalloped arch.
            RepaintBoundary(
              child: CustomPaint(
                painter: _backgroundPainter,
                isComplex: true,
                willChange: false,
              ),
            ),

            // Layer 2: Flowing translucent purple silk waves & nebula haze.
            RepaintBoundary(
              child: CustomPaint(
                painter: _wavesPainter,
                willChange: true,
              ),
            ),

            // Layer 3: Twinkling pinpoint stars, dust motes, and 4-point flares.
            RepaintBoundary(
              child: CustomPaint(
                painter: _starfieldPainter,
                willChange: true,
              ),
            ),

            // Layer 4: Breathing circular glass orb & volumetric radial rays.
            RepaintBoundary(
              child: CustomPaint(
                painter: _orbPainter,
                willChange: true,
              ),
            ),

            // Layer 5: Left & right crescents gliding in and interlocking cleanly.
            RepaintBoundary(
              child: CustomPaint(
                painter: _crescentsPainter,
                willChange: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
