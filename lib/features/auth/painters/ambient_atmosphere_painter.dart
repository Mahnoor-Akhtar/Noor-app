import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/auth_form_data.dart';

/// Paints the subtle ambient cosmic atmosphere: twinkling pinpoint stars,
/// glowing nebula particles, side billowing purple clouds, and the variant-
/// specific bottom decoration (flowing purple waves on Sign Up, billowing
/// clouds + dark corner botanical leaves on Sign In).
class AmbientAtmospherePainter extends CustomPainter {
  AmbientAtmospherePainter({
    required this.variant,
    required Animation<double> ambientAnimation,
  })  : _ambientAnimation = ambientAnimation,
        _stars = _generateStars(),
        _particles = _generateParticles(),
        super(repaint: ambientAnimation);

  final CosmicAuthVariant variant;
  final Animation<double> _ambientAnimation;
  final List<_AmbientStar> _stars;
  final List<_AmbientParticle> _particles;

  static List<_AmbientStar> _generateStars() {
    final rng = math.Random(71042);
    const palette = [
      Color(0xFFFFFFFF),
      Color(0xFFF3D4FF),
      Color(0xFFD69EFF),
      Color(0xFFFFD8F0),
    ];

    return List<_AmbientStar>.generate(165, (i) {
      return _AmbientStar(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.40 + rng.nextDouble() * 0.90,
        baseAlpha: 0.26 + rng.nextDouble() * 0.68,
        phase: rng.nextDouble() * math.pi * 2.0,
        harmonic: 1 + (i % 3),
        color: palette[i % palette.length],
      );
    });
  }

  static List<_AmbientParticle> _generateParticles() {
    final rng = math.Random(30819);
    const palette = [
      Color(0xFFFBE0FF),
      Color(0xFFCC78FF),
      Color(0xFFFFC0EA),
      Color(0xFFFFFFFF),
    ];

    return List<_AmbientParticle>.generate(75, (i) {
      return _AmbientParticle(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.60 + rng.nextDouble() * 1.40,
        baseAlpha: 0.24 + rng.nextDouble() * 0.56,
        phase: rng.nextDouble() * math.pi * 2.0,
        harmonic: 1 + (i % 2),
        drift: 1.5 + rng.nextDouble() * 2.8,
        color: palette[i % palette.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final twoPiT = _ambientAnimation.value * 2.0 * math.pi;

    _paintStarsAndParticles(canvas, size, twoPiT);
    _paintSideClouds(canvas, size, twoPiT);

    if (variant == CosmicAuthVariant.signUp) {
      _paintBottomWaves(canvas, size, twoPiT);
    } else {
      _paintBottomClouds(canvas, size, twoPiT);
      _paintCornerBotanicalLeaves(canvas, size);
    }
  }

  void _paintStarsAndParticles(Canvas canvas, Size size, double twoPiT) {
    final dotPaint = Paint()..style = PaintingStyle.fill;
    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);

    for (final star in _stars) {
      final twinkle =
          0.62 + 0.38 * math.sin(twoPiT * star.harmonic + star.phase);
      dotPaint.color = star.color.withValues(
        alpha: (star.baseAlpha * twinkle).clamp(0.0, 1.0),
      );
      canvas.drawCircle(
        Offset(star.nx * size.width, star.ny * size.height),
        star.radius,
        dotPaint,
      );
    }

    for (final mote in _particles) {
      final angle = twoPiT * mote.harmonic + mote.phase;
      final twinkle = 0.55 + 0.45 * math.sin(angle);
      final pos = Offset(
        mote.nx * size.width + math.cos(angle) * mote.drift,
        mote.ny * size.height + math.sin(angle * 0.5 + mote.phase) * mote.drift,
      );
      final alpha = (mote.baseAlpha * twinkle).clamp(0.0, 1.0);
      if (mote.radius > 1.25) {
        glowPaint.color = mote.color.withValues(alpha: alpha * 0.55);
        canvas.drawCircle(pos, mote.radius * 1.9, glowPaint);
      }
      dotPaint.color = mote.color.withValues(alpha: alpha);
      canvas.drawCircle(pos, mote.radius, dotPaint);
    }

    // Prominent 4-point star at the top crown of the Noor orb + accents.
    const flares = [
      (0.500, 0.056, 0.018, 0.0),
      (0.755, 0.145, 0.011, 1.4),
      (0.240, 0.130, 0.010, 2.7),
      (0.042, 0.655, 0.014, 0.8),
      (0.955, 0.605, 0.012, 3.6),
    ];
    for (final f in flares) {
      final pulse = 0.78 + 0.22 * math.sin(twoPiT + f.$4);
      _paintFourPointFlare(
        canvas,
        Offset(size.width * f.$1, size.height * f.$2),
        size.width * f.$3 * pulse,
        pulse,
      );
    }
  }

  void _paintFourPointFlare(
    Canvas canvas,
    Offset center,
    double radius,
    double intensity,
  ) {
    canvas.drawCircle(
      center,
      radius * 1.2,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          radius * 1.2,
          [
            Color.fromARGB((185 * intensity).round(), 255, 224, 255),
            Color.fromARGB((95 * intensity).round(), 202, 102, 255),
            const Color(0x008A2BE2),
          ],
          const [0.0, 0.35, 1.0],
        ),
    );

    final cw = radius * 0.06;
    final starPath = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx + cw, center.dy - cw, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx + cw, center.dy + cw, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx - cw, center.dy + cw, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx - cw, center.dy - cw, center.dx, center.dy - radius)
      ..close();

    canvas.drawPath(
      starPath,
      Paint()
        ..blendMode = BlendMode.plus
        ..color = Colors.white.withValues(alpha: 0.94 * intensity),
    );
  }

  void _paintSideClouds(Canvas canvas, Size size, double twoPiT) {
    final w = size.width;
    final h = size.height;
    final driftX = math.sin(twoPiT) * w * 0.010;
    final driftY = math.cos(twoPiT) * h * 0.004;

    // Left cumulus cloud bank beside the mosque & upper card.
    const leftPuffs = [
      (-0.02, 0.31, 0.13),
      (0.06, 0.33, 0.12),
      (0.13, 0.35, 0.10),
      (-0.03, 0.39, 0.14),
      (0.05, 0.42, 0.11),
      (-0.04, 0.48, 0.12),
    ];
    for (var i = 0; i < leftPuffs.length; i++) {
      final p = leftPuffs[i];
      _paintCloudPuff(
        canvas,
        Offset(w * p.$1 + driftX, h * p.$2 + driftY),
        w * p.$3,
        highlightAngle: -0.6,
        alpha: 0.88 - i * 0.06,
      );
    }

    // Right cumulus cloud bank beside the mosque & upper card.
    const rightPuffs = [
      (1.02, 0.31, 0.13),
      (0.94, 0.33, 0.12),
      (0.87, 0.35, 0.10),
      (1.03, 0.39, 0.14),
      (0.95, 0.42, 0.11),
      (1.04, 0.48, 0.12),
    ];
    for (var i = 0; i < rightPuffs.length; i++) {
      final p = rightPuffs[i];
      _paintCloudPuff(
        canvas,
        Offset(w * p.$1 - driftX, h * p.$2 - driftY),
        w * p.$3,
        highlightAngle: -2.5,
        alpha: 0.88 - i * 0.06,
      );
    }
  }

  void _paintBottomWaves(Canvas canvas, Size size, double twoPiT) {
    final w = size.width;
    final h = size.height;
    final s1 = math.sin(twoPiT) * h * 0.005;
    final s2 = math.cos(twoPiT) * h * 0.006;

    final waves = [
      (
        Path()
          ..moveTo(-w * 0.05, h * 0.90 + s1)
          ..cubicTo(w * 0.22, h * 0.96 - s1, w * 0.56, h * 0.92 + s1, w * 1.05, h * 0.86 - s1),
        const Color(0x88AE42F8),
        const Color(0x4A581096),
      ),
      (
        Path()
          ..moveTo(-w * 0.05, h * 0.94 - s2)
          ..cubicTo(w * 0.20, h * 0.88 + s2, w * 0.50, h * 0.99 - s2, w * 1.05, h * 0.91 + s2),
        const Color(0xAAC86BFF),
        const Color(0x586E16B8),
      ),
      (
        Path()
          ..moveTo(-w * 0.05, h * 0.98 + s1)
          ..cubicTo(w * 0.28, h * 0.92 - s1, w * 0.65, h * 1.00 + s1, w * 1.05, h * 0.95 - s1),
        const Color(0xBBDA8CFF),
        const Color(0x647A1EC8),
      ),
    ];

    for (final wave in waves) {
      final fillPath = Path.from(wave.$1)
        ..lineTo(w * 1.05, h * 1.04)
        ..lineTo(-w * 0.05, h * 1.04)
        ..close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(w * 0.5, h * 0.88),
            Offset(w * 0.5, h * 1.03),
            [wave.$3, const Color(0x1813012B)],
          ),
      );
      canvas.drawPath(
        wave.$1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0)
          ..color = wave.$2.withValues(alpha: 0.45),
      );
      canvas.drawPath(
        wave.$1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = wave.$2,
      );
    }
  }

  void _paintBottomClouds(Canvas canvas, Size size, double twoPiT) {
    final w = size.width;
    final h = size.height;
    final drift = math.sin(twoPiT) * w * 0.008;

    const puffs = [
      (0.02, 0.96, 0.16),
      (0.14, 0.94, 0.15),
      (0.26, 0.97, 0.14),
      (0.38, 0.99, 0.13),
      (0.50, 1.00, 0.13),
      (0.62, 0.99, 0.13),
      (0.75, 0.97, 0.14),
      (0.86, 0.94, 0.15),
      (0.98, 0.96, 0.16),
    ];

    for (var i = 0; i < puffs.length; i++) {
      final p = puffs[i];
      _paintCloudPuff(
        canvas,
        Offset(w * p.$1 + (i.isEven ? drift : -drift), h * p.$2),
        w * p.$3,
        highlightAngle: -math.pi / 2,
        alpha: 0.92,
      );
    }
  }

  void _paintCloudPuff(
    Canvas canvas,
    Offset center,
    double radius, {
    required double highlightAngle,
    required double alpha,
  }) {
    final rimOffset = Offset(
      math.cos(highlightAngle) * radius * 0.35,
      math.sin(highlightAngle) * radius * 0.35,
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.18)
        ..shader = ui.Gradient.radial(
          center + rimOffset,
          radius * 1.2,
          [
            Color.fromRGBO(118, 42, 206, 0.78 * alpha),
            Color.fromRGBO(56, 12, 118, 0.90 * alpha),
            Color.fromRGBO(18, 2, 42, 0.94 * alpha),
          ],
          const [0.0, 0.52, 1.0],
        ),
    );
  }

  void _paintCornerBotanicalLeaves(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final leafPaint = Paint()..color = const Color(0xEE0D0122);

    void drawLeaf(Offset base, double angle, double length, double width) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-width, -length * 0.45, 0, -length)
        ..quadraticBezierTo(width, -length * 0.45, 0, 0)
        ..close();
      canvas.drawPath(leaf, leafPaint);
      canvas.restore();
    }

    // Bottom-left foliage sprig matching Sign in.png.
    final leftOrigin = Offset(-w * 0.02, h * 1.02);
    for (final spec in [
      (0.28, 0.14, 0.028),
      (0.52, 0.17, 0.032),
      (0.78, 0.15, 0.028),
      (1.04, 0.12, 0.024),
    ]) {
      drawLeaf(leftOrigin, spec.$1, h * spec.$2, w * spec.$3);
    }

    // Bottom-right foliage sprig matching Sign in.png.
    final rightOrigin = Offset(w * 1.02, h * 1.02);
    for (final spec in [
      (-0.28, 0.14, 0.028),
      (-0.52, 0.17, 0.032),
      (-0.78, 0.15, 0.028),
      (-1.04, 0.12, 0.024),
    ]) {
      drawLeaf(rightOrigin, spec.$1, h * spec.$2, w * spec.$3);
    }
  }

  @override
  bool shouldRepaint(covariant AmbientAtmospherePainter oldDelegate) =>
      oldDelegate.variant != variant;
}

class _AmbientStar {
  const _AmbientStar({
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

class _AmbientParticle {
  const _AmbientParticle({
    required this.nx,
    required this.ny,
    required this.radius,
    required this.baseAlpha,
    required this.phase,
    required this.harmonic,
    required this.drift,
    required this.color,
  });

  final double nx;
  final double ny;
  final double radius;
  final double baseAlpha;
  final double phase;
  final int harmonic;
  final double drift;
  final Color color;
}
