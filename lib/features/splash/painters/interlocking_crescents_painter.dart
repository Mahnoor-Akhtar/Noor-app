import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'splash_layout.dart';

/// Paints the two sculpted 3D translucent glass interlocking crescent moons.
///
/// Over a 3-second timeline (`0.0 -> 1.0`):
/// - Without any rotation, the left crescent enters from the left and the
///   right crescent enters from the right, smoothly decelerating toward center.
/// - They meet and interlock into the exact logo from `Splash.png`.
/// - A subtle glow bloom and gentle scale/breathing pulse highlights the lock,
///   then holds cleanly in the completed state for the remaining moment.
class InterlockingCrescentsPainter extends CustomPainter {
  InterlockingCrescentsPainter({required Animation<double> splashAnimation})
      : _splashAnimation = splashAnimation,
        super(repaint: splashAnimation);

  final Animation<double> _splashAnimation;

  static const Curve _entryCurve = Cubic(0.16, 1.0, 0.30, 1.0);
  static const Curve _fadeInCurve = Interval(0.0, 0.24, curve: Curves.easeOut);

  @override
  void paint(Canvas canvas, Size size) {
    final layout = SplashLayout.fromSize(size);
    final r = layout.orbRadius;
    final t = _splashAnimation.value.clamp(0.0, 1.0);

    // 1. Entry movement: 0.04 -> 0.62 (~0.12s to ~1.86s), leaving ~1.14s to
    //    bloom and hold the completed interlocking logo.
    final entryRaw = ((t - 0.04) / 0.58).clamp(0.0, 1.0);
    final entryProgress = _entryCurve.transform(entryRaw);
    final entryOpacity = _fadeInCurve.transform(t);
    final entryScale = 0.86 + 0.14 * entryProgress;

    // Start outside/away from the center orb on left and right.
    final startOffset = math.max(r * 2.35, size.width * 0.46);
    final currentOffset = startOffset * (1.0 - entryProgress);

    // 2. Interlock bloom & subtle scale/breathing pulse (0.56 -> 0.90),
    //    settling to a steady 1.0 hold from 0.90 -> 1.00.
    final bloomPhase = ((t - 0.56) / 0.34).clamp(0.0, 1.0);
    final meetPulse = math.sin(math.pi * bloomPhase);
    final breathScale = 1.0 + 0.026 * meetPulse;
    final glowIntensity = 0.28 + 0.72 * meetPulse;

    final leftCenter = layout.orbCenter + Offset(-currentOffset, 0.0);
    final rightCenter = layout.orbCenter + Offset(currentOffset, 0.0);

    final leftMoon = _buildLeftCrescent(r);
    final leftFacet = _buildLeftInnerFacet(r);
    final leftRidge = _buildLeftRidgeLine(r);

    final rightMoon = _buildRightCrescent(r);
    final rightFacet = _buildRightInnerFacet(r);
    final rightRidge = _buildRightRidgeLine(r);

    // Subtle central luminescence flash right as the two crescents interlock.
    if (meetPulse > 0.001) {
      final lockFlashPaint = Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          layout.orbCenter,
          r * 0.95,
          [
            Color.fromARGB((78 * meetPulse).round(), 255, 232, 255),
            Color.fromARGB((62 * meetPulse).round(), 196, 98, 255),
            const Color(0x00870ED5),
          ],
          const [0.0, 0.45, 1.0],
        );
      canvas.drawCircle(layout.orbCenter, r * 0.95, lockFlashPaint);
    }

    // Left crescent entering from the left (zero rotation).
    _paintMoonBranch(
      canvas: canvas,
      center: leftCenter,
      scale: entryScale * breathScale,
      opacity: entryOpacity,
      bodyPath: leftMoon,
      facetPath: leftFacet,
      ridgePath: leftRidge,
      radius: r,
      bodyStart: Offset(-r * 0.72, -r * 0.36),
      bodyEnd: Offset(r * 0.22, r * 0.30),
      specularCenter: Offset(-r * 0.45, r * 0.16),
      glowIntensity: glowIntensity,
    );

    // Right crescent entering from the right (zero rotation).
    _paintMoonBranch(
      canvas: canvas,
      center: rightCenter,
      scale: entryScale * breathScale,
      opacity: entryOpacity,
      bodyPath: rightMoon,
      facetPath: rightFacet,
      ridgePath: rightRidge,
      radius: r,
      bodyStart: Offset(r * 0.72, r * 0.34),
      bodyEnd: Offset(-r * 0.14, -r * 0.36),
      specularCenter: Offset(r * 0.46, -r * 0.10),
      glowIntensity: glowIntensity,
      extraSpecularCenter: Offset(r * 0.30, r * 0.34),
    );
  }

  void _paintMoonBranch({
    required Canvas canvas,
    required Offset center,
    required double scale,
    required double opacity,
    required Path bodyPath,
    required Path facetPath,
    required Path ridgePath,
    required double radius,
    required Offset bodyStart,
    required Offset bodyEnd,
    required Offset specularCenter,
    required double glowIntensity,
    Offset? extraSpecularCenter,
  }) {
    if (opacity <= 0.001) return;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    // Soft cosmic purple aura around the crescent.
    final auraPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.075
      ..blendMode = BlendMode.plus
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.055)
      ..color = Color.fromARGB(
        ((96 + 44 * glowIntensity) * opacity).round().clamp(0, 255),
        184,
        82,
        255,
      );
    canvas.drawPath(bodyPath, auraPaint);

    // Base translucent violet-to-lavender crystal body.
    final bodyPaint = Paint()
      ..shader = ui.Gradient.linear(
        bodyStart,
        bodyEnd,
        [
          Color.fromRGBO(106, 51, 166, 0.89 * opacity),
          Color.fromRGBO(152, 96, 205, 0.92 * opacity),
          Color.fromRGBO(228, 194, 248, 0.96 * opacity),
          Color.fromRGBO(255, 255, 255, 0.98 * opacity),
        ],
        const [0.0, 0.40, 0.76, 1.0],
      );
    canvas.drawPath(bodyPath, bodyPaint);

    // Clipped internal sculpting: facet sheen, specular bloom, and ridge.
    canvas.save();
    canvas.clipPath(bodyPath);

    final facetPaint = Paint()
      ..shader = ui.Gradient.linear(
        bodyEnd,
        bodyStart,
        [
          Color.fromRGBO(255, 255, 255, 0.97 * opacity),
          Color.fromRGBO(234, 198, 250, 0.88 * opacity),
          Color.fromRGBO(152, 88, 210, 0.36 * opacity),
          Color.fromRGBO(96, 32, 160, 0.06 * opacity),
        ],
        const [0.0, 0.34, 0.70, 1.0],
      );
    canvas.drawPath(facetPath, facetPaint);

    _paintSpecularHotspot(
      canvas,
      specularCenter,
      radius * 0.28,
      (0.72 + 0.18 * glowIntensity) * opacity,
    );

    if (extraSpecularCenter != null) {
      _paintSpecularHotspot(
        canvas,
        extraSpecularCenter,
        radius * 0.22,
        (0.58 + 0.18 * glowIntensity) * opacity,
      );
    }

    final ridgeGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.4, radius * 0.020)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.014)
      ..color = Color.fromRGBO(244, 216, 255, 0.54 * opacity);
    canvas.drawPath(ridgePath, ridgeGlowPaint);

    final ridgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, radius * 0.007)
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(
        bodyStart,
        bodyEnd,
        [
          Color.fromRGBO(255, 255, 255, 0.20 * opacity),
          Color.fromRGBO(251, 235, 255, 0.89 * opacity),
          Color.fromRGBO(221, 166, 255, 0.53 * opacity),
        ],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawPath(ridgePath, ridgePaint);

    canvas.restore();

    // Outer luminous magenta-lilac glass rim.
    final rimGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.2, radius * 0.016)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.011)
      ..color = Color.fromARGB(
        ((148 + 42 * glowIntensity) * opacity).round().clamp(0, 255),
        210,
        122,
        255,
      );
    canvas.drawPath(bodyPath, rimGlow);

    final rimStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, radius * 0.0085)
      ..strokeJoin = StrokeJoin.round
      ..shader = ui.Gradient.linear(
        bodyStart,
        bodyEnd,
        [
          Color.fromRGBO(185, 104, 246, 0.91 * opacity),
          Color.fromRGBO(246, 226, 255, 0.97 * opacity),
          Color.fromRGBO(255, 255, 255, opacity),
        ],
        const [0.0, 0.52, 1.0],
      );
    canvas.drawPath(bodyPath, rimStroke);

    canvas.restore();
  }

  void _paintSpecularHotspot(
    Canvas canvas,
    Offset center,
    double radius,
    double opacity,
  ) {
    final paint = Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(
        center,
        radius,
        [
          Color.fromARGB((220 * opacity).round().clamp(0, 255), 255, 250, 255),
          Color.fromARGB((115 * opacity).round().clamp(0, 255), 238, 194, 255),
          const Color(0x00B866FF),
        ],
        const [0.0, 0.42, 1.0],
      );
    canvas.drawCircle(center, radius, paint);
  }

  /// Left crescent outer boundary matching Splash.png normalized coordinates.
  Path _buildLeftCrescent(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.60 * r)
      ..cubicTo(-0.52 * r, -0.60 * r, -0.75 * r, -0.32 * r, -0.75 * r, -0.02 * r)
      ..cubicTo(-0.75 * r, 0.28 * r, -0.46 * r, 0.45 * r, -0.06 * r, 0.40 * r)
      ..cubicTo(0.14 * r, 0.37 * r, 0.26 * r, 0.20 * r, 0.31 * r, 0.01 * r)
      ..cubicTo(0.12 * r, 0.13 * r, -0.16 * r, 0.12 * r, -0.33 * r, -0.05 * r)
      ..cubicTo(-0.48 * r, -0.22 * r, -0.42 * r, -0.48 * r, -0.08 * r, -0.60 * r)
      ..close();
  }

  Path _buildLeftRidgeLine(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.60 * r)
      ..cubicTo(-0.48 * r, -0.50 * r, -0.62 * r, -0.16 * r, -0.52 * r, 0.12 * r)
      ..cubicTo(-0.40 * r, 0.33 * r, 0.01 * r, 0.33 * r, 0.31 * r, 0.01 * r);
  }

  Path _buildLeftInnerFacet(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.60 * r)
      ..cubicTo(-0.48 * r, -0.50 * r, -0.62 * r, -0.16 * r, -0.52 * r, 0.12 * r)
      ..cubicTo(-0.40 * r, 0.33 * r, 0.01 * r, 0.33 * r, 0.31 * r, 0.01 * r)
      ..cubicTo(0.12 * r, 0.13 * r, -0.16 * r, 0.12 * r, -0.33 * r, -0.05 * r)
      ..cubicTo(-0.48 * r, -0.22 * r, -0.42 * r, -0.48 * r, -0.08 * r, -0.60 * r)
      ..close();
  }

  /// Right crescent outer boundary matching Splash.png normalized coordinates.
  Path _buildRightCrescent(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.34 * r)
      ..cubicTo(0.20 * r, -0.52 * r, 0.56 * r, -0.46 * r, 0.70 * r, -0.18 * r)
      ..cubicTo(0.81 * r, 0.04 * r, 0.74 * r, 0.36 * r, 0.48 * r, 0.53 * r)
      ..cubicTo(0.22 * r, 0.69 * r, -0.12 * r, 0.65 * r, -0.35 * r, 0.53 * r)
      ..cubicTo(-0.06 * r, 0.52 * r, 0.24 * r, 0.40 * r, 0.38 * r, 0.19 * r)
      ..cubicTo(0.51 * r, -0.02 * r, 0.34 * r, -0.33 * r, -0.08 * r, -0.34 * r)
      ..close();
  }

  Path _buildRightRidgeLine(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.34 * r)
      ..cubicTo(0.28 * r, -0.42 * r, 0.57 * r, -0.18 * r, 0.57 * r, 0.10 * r)
      ..cubicTo(0.55 * r, 0.38 * r, 0.14 * r, 0.59 * r, -0.35 * r, 0.53 * r);
  }

  Path _buildRightInnerFacet(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.34 * r)
      ..cubicTo(0.28 * r, -0.42 * r, 0.57 * r, -0.18 * r, 0.57 * r, 0.10 * r)
      ..cubicTo(0.55 * r, 0.38 * r, 0.14 * r, 0.59 * r, -0.35 * r, 0.53 * r)
      ..cubicTo(-0.06 * r, 0.52 * r, 0.24 * r, 0.40 * r, 0.38 * r, 0.19 * r)
      ..cubicTo(0.51 * r, -0.02 * r, 0.34 * r, -0.33 * r, -0.08 * r, -0.34 * r)
      ..close();
  }

  @override
  bool shouldRepaint(covariant InterlockingCrescentsPainter oldDelegate) => false;
}
