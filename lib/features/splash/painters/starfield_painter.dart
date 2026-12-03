import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the deep-space starfield: ~210 pinpoint stars, ~150 fine glowing
/// nebula dust motes, and 12 delicate 4-pointed flare stars with subtle twinkle.
class StarfieldPainter extends CustomPainter {
  StarfieldPainter({required Animation<double> repaint})
      : _animation = repaint,
        _pinpointStars = _generatePinpointStars(),
        _dustParticles = _generateDustParticles(),
        super(repaint: repaint);

  final Animation<double> _animation;
  final List<_StarPoint> _pinpointStars;
  final List<_DustParticle> _dustParticles;

  /// Delicate 4-point flare stars matching the exact hero stars in Splash.png.
  static const List<_HeroStar> _heroStars = [
    _HeroStar(0.275, 0.255, 0.019, 0.96, 0.0, 1),
    _HeroStar(0.780, 0.190, 0.017, 0.92, 1.3, 2),
    _HeroStar(0.852, 0.642, 0.019, 0.95, 2.4, 1),
    _HeroStar(0.132, 0.872, 0.015, 0.90, 3.8, 2),
    _HeroStar(0.500, 0.945, 0.017, 0.94, 4.7, 1),
    _HeroStar(0.265, 0.680, 0.012, 0.80, 0.9, 3),
    _HeroStar(0.562, 0.720, 0.009, 0.72, 2.9, 2),
    _HeroStar(0.865, 0.785, 0.011, 0.78, 5.1, 3),
    _HeroStar(0.365, 0.755, 0.010, 0.75, 1.8, 2),
    _HeroStar(0.915, 0.880, 0.010, 0.72, 4.2, 3),
    _HeroStar(0.055, 0.450, 0.009, 0.70, 3.1, 2),
    _HeroStar(0.710, 0.275, 0.009, 0.68, 0.4, 3),
  ];

  static List<_StarPoint> _generatePinpointStars() {
    final rng = math.Random(42019);
    const palette = [
      Color(0xFFFFFFFF),
      Color(0xFFF3D8FF),
      Color(0xFFD5A6FF),
      Color(0xFFFFDDF7),
    ];

    return List<_StarPoint>.generate(210, (index) {
      return _StarPoint(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.35 + rng.nextDouble() * 0.85,
        baseAlpha: 0.25 + rng.nextDouble() * 0.65,
        phase: rng.nextDouble() * math.pi * 2.0,
        harmonic: 1 + (index % 3),
        color: palette[index % palette.length],
      );
    });
  }

  static List<_DustParticle> _generateDustParticles() {
    final rng = math.Random(90125);
    const palette = [
      Color(0xFFF8D0FF),
      Color(0xFFD98BFF),
      Color(0xFFFFC2E8),
      Color(0xFFFFFFFF),
    ];

    return List<_DustParticle>.generate(155, (index) {
      final inBottomWaves = index >= 92;
      final double nx;
      final double ny;
      if (inBottomWaves) {
        nx = rng.nextDouble();
        ny = 0.71 + rng.nextDouble() * 0.27;
      } else {
        // Dense sparkling stardust along the diagonal nebula & side swirls.
        final bandT = rng.nextDouble();
        nx = 0.04 + bandT * 0.92;
        final bandCenterY = 0.69 - bandT * 0.35;
        ny = (bandCenterY + (rng.nextDouble() - 0.5) * 0.14).clamp(0.04, 0.96);
      }

      return _DustParticle(
        nx: nx,
        ny: ny,
        radius: 0.42 + rng.nextDouble() * 0.95,
        baseAlpha: 0.22 + rng.nextDouble() * 0.62,
        phase: rng.nextDouble() * math.pi * 2.0,
        harmonic: 1 + (index % 2),
        driftRadius: 1.2 + rng.nextDouble() * 2.4,
        color: palette[index % palette.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final twoPiT = _animation.value * 2.0 * math.pi;

    final dotPaint = Paint()..style = PaintingStyle.fill;
    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    // 1. Pinpoint background stars with subtle independent twinkle.
    for (final star in _pinpointStars) {
      final twinkle =
          0.62 + 0.38 * math.sin(twoPiT * star.harmonic + star.phase);
      final alpha = (star.baseAlpha * twinkle).clamp(0.0, 1.0);
      dotPaint.color = star.color.withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(star.nx * size.width, star.ny * size.height),
        star.radius,
        dotPaint,
      );
    }

    // 2. Fine glowing nebula stardust motes.
    for (final mote in _dustParticles) {
      final angle = twoPiT * mote.harmonic + mote.phase;
      final twinkle = 0.55 + 0.45 * math.sin(angle);
      final dx = math.cos(angle) * mote.driftRadius;
      final dy = math.sin(angle * 0.5 + mote.phase) * mote.driftRadius * 0.65;
      final pos = Offset(mote.nx * size.width + dx, mote.ny * size.height + dy);
      final alpha = (mote.baseAlpha * twinkle).clamp(0.0, 1.0);

      if (mote.radius > 1.05) {
        glowPaint.color = mote.color.withValues(alpha: alpha * 0.55);
        canvas.drawCircle(pos, mote.radius * 1.8, glowPaint);
      }
      dotPaint.color = mote.color.withValues(alpha: alpha);
      canvas.drawCircle(pos, mote.radius, dotPaint);
    }

    // 3. Delicate 4-pointed flare stars.
    for (final hero in _heroStars) {
      final pulse =
          0.78 + 0.22 * math.sin(twoPiT * hero.harmonic + hero.phase);
      final center = Offset(hero.nx * size.width, hero.ny * size.height);
      final spikeRadius =
          size.width * hero.radiusFraction * (0.92 + 0.12 * pulse);
      _paintFourPointStar(canvas, center, spikeRadius, hero.opacity * pulse);
    }
  }

  void _paintFourPointStar(
    Canvas canvas,
    Offset center,
    double spikeRadius,
    double intensity,
  ) {
    final haloRadius = spikeRadius * 1.15;
    final haloPaint = Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(
        center,
        haloRadius,
        [
          Color.fromARGB((180 * intensity).round(), 255, 224, 255),
          Color.fromARGB((105 * intensity).round(), 210, 96, 255),
          const Color(0x008A2BE2),
        ],
        const [0.0, 0.32, 1.0],
      );
    canvas.drawCircle(center, haloRadius, haloPaint);

    // Razor-thin 4-point celestial flare cross.
    final coreWidth = spikeRadius * 0.055;
    final starPath = Path()
      ..moveTo(center.dx, center.dy - spikeRadius)
      ..quadraticBezierTo(
        center.dx + coreWidth * 0.55,
        center.dy - coreWidth * 0.55,
        center.dx + spikeRadius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + coreWidth * 0.55,
        center.dy + coreWidth * 0.55,
        center.dx,
        center.dy + spikeRadius,
      )
      ..quadraticBezierTo(
        center.dx - coreWidth * 0.55,
        center.dy + coreWidth * 0.55,
        center.dx - spikeRadius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - coreWidth * 0.55,
        center.dy - coreWidth * 0.55,
        center.dx,
        center.dy - spikeRadius,
      )
      ..close();

    canvas.drawPath(
      starPath,
      Paint()
        ..blendMode = BlendMode.plus
        ..color =
            Colors.white.withValues(alpha: (0.96 * intensity).clamp(0.0, 1.0)),
    );

    canvas.drawCircle(
      center,
      math.max(1.0, spikeRadius * 0.09),
      Paint()..color = Colors.white.withValues(alpha: intensity.clamp(0.0, 1.0)),
    );
  }

  @override
  bool shouldRepaint(covariant StarfieldPainter oldDelegate) => false;
}

class _StarPoint {
  const _StarPoint({
    required this.nx,
    required this.ny,
    required this.radius,
    required this.baseAlpha,
    required this.phase,
    required this.harmonic,
    required this.color,
  });

  final double nx;
  final double ny;
  final double radius;
  final double baseAlpha;
  final double phase;
  final int harmonic;
  final Color color;
}

class _DustParticle {
  const _DustParticle({
    required this.nx,
    required this.ny,
    required this.radius,
    required this.baseAlpha,
    required this.phase,
    required this.harmonic,
    required this.driftRadius,
    required this.color,
  });

  final double nx;
  final double ny;
  final double radius;
  final double baseAlpha;
  final double phase;
  final int harmonic;
  final double driftRadius;
  final Color color;
}

class _HeroStar {
  const _HeroStar(
    this.nx,
    this.ny,
    this.radiusFraction,
    this.opacity,
    this.phase,
    this.harmonic,
  );

  final double nx;
  final double ny;
  final double radiusFraction;
  final double opacity;
  final double phase;
  final int harmonic;
}
