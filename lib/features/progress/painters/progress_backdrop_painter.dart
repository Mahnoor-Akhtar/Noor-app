import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the cosmic night sky, twinkling stars, centered glowing crescent moon,
/// illuminated mosque silhouette, and purple atmospheric clouds matching `Progress.png`.
class ProgressBackdropPainter extends CustomPainter {
  ProgressBackdropPainter({required Animation<double> ambientAnimation})
      : _ambientAnimation = ambientAnimation,
        _stars = _generateStars(),
        super(repaint: ambientAnimation);

  final Animation<double> _ambientAnimation;
  final List<_ProgressStar> _stars;

  static List<_ProgressStar> _generateStars() {
    final rng = math.Random(94213);
    const palette = [
      Color(0xFFFFFFFF),
      Color(0xFFF4D8FF),
      Color(0xFFD69EFF),
      Color(0xFFFFDDF2),
    ];

    return List<_ProgressStar>.generate(165, (i) {
      return _ProgressStar(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.38 + rng.nextDouble() * 0.85,
        baseAlpha: 0.26 + rng.nextDouble() * 0.66,
        phase: rng.nextDouble() * math.pi * 2.0,
        harmonic: 1 + (i % 3),
        color: palette[i % palette.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final twoPiT = _ambientAnimation.value * 2.0 * math.pi;
    final breath = 0.5 + 0.5 * math.sin(twoPiT * 2.0);
    final moonCenter = Offset(w * 0.500, h * 0.145);

    // 1. Deep purple cosmic night sky.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          moonCenter,
          size.longestSide * 0.82,
          const [
            Color(0xFF330A6C),
            Color(0xFF1A0442),
            Color(0xFF0C0123),
            Color(0xFF060014),
          ],
          const [0.0, 0.28, 0.64, 1.0],
        ),
    );

    // Subtle diagonal cosmic nebula streak in the upper sky.
    final streak = Path()
      ..moveTo(w * 0.45, h * 0.25)
      ..lineTo(w * 1.05, h * 0.04)
      ..lineTo(w * 1.08, h * 0.16)
      ..lineTo(w * 0.55, h * 0.32)
      ..close();
    canvas.drawPath(
      streak,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.06)
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, h * 0.26),
          Offset(w, h * 0.08),
          const [
            Color(0x00521299),
            Color(0x369C34FF),
            Color(0x165E14B2),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // 2. Twinkling pinpoint stars & 4-point hero flares.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final s in _stars) {
      final twinkle = 0.62 + 0.38 * math.sin(twoPiT * s.harmonic + s.phase);
      dotPaint.color = s.color.withValues(
        alpha: (s.baseAlpha * twinkle).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(s.nx * w, s.ny * h), s.radius, dotPaint);
    }

    _paintFourPointStar(canvas, Offset(w * 0.840, h * 0.092), w * 0.015, twoPiT);
    _paintFourPointStar(canvas, Offset(w * 0.165, h * 0.115), w * 0.010, twoPiT + 1.5);
    _paintFourPointStar(canvas, Offset(w * 0.145, h * 0.960), w * 0.011, twoPiT + 2.8);

    // 3. Glowing white-lavender crescent moon centered above the mosque.
    _paintGlowingCrescentMoon(canvas, size, moonCenter, breath);

    // 4. Grand Islamic mosque silhouette with warm glowing windows.
    _paintMosqueSilhouette(canvas, size, breath);

    // 5. Drifting purple clouds flanking the mosque & peeking at the bottom.
    _paintClouds(canvas, size, twoPiT);
  }

  void _paintFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    double phase,
  ) {
    final pulse = 0.78 + 0.22 * math.sin(phase);
    final r = radius * pulse;
    final cw = r * 0.065;

    canvas.drawCircle(
      center,
      r * 1.3,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * 1.3,
          [
            Color.fromARGB((185 * pulse).round(), 255, 224, 255),
            Color.fromARGB((95 * pulse).round(), 202, 102, 255),
            const Color(0x008A2BE2),
          ],
          const [0.0, 0.35, 1.0],
        ),
    );

    final star = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx + cw, center.dy - cw, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx + cw, center.dy + cw, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx - cw, center.dy + cw, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx - cw, center.dy - cw, center.dx, center.dy - r)
      ..close();

    canvas.drawPath(
      star,
      Paint()
        ..blendMode = BlendMode.plus
        ..color = Colors.white.withValues(alpha: 0.95 * pulse),
    );
  }

  void _paintGlowingCrescentMoon(
    Canvas canvas,
    Size size,
    Offset center,
    double breath,
  ) {
    final r = math.min(size.width * 0.095, size.height * 0.056);

    // Radiant violet-white cosmic aura behind the moon.
    canvas.drawCircle(
      center,
      r * (2.0 + 0.08 * breath),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * (2.0 + 0.08 * breath),
          [
            Color.fromARGB((150 + 28 * breath).round(), 220, 148, 255),
            const Color(0x669222EB),
            const Color(0x00000000),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    final outer = Path()
      ..addOval(Rect.fromCircle(center: center, radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(r * 0.32, -r * 0.34),
          radius: r * 0.84,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);

    canvas.drawPath(
      crescent,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
        ..color = const Color(0xAAEEB8FF),
    );

    canvas.drawPath(
      crescent,
      Paint()
        ..shader = ui.Gradient.radial(
          center + Offset(-r * 0.30, r * 0.25),
          r * 1.4,
          const [
            Color(0xFFFFFFFF),
            Color(0xFFF6DEFF),
            Color(0xFFCB86FF),
          ],
          const [0.0, 0.52, 1.0],
        ),
    );
  }

  void _paintMosqueSilhouette(Canvas canvas, Size size, double breath) {
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.278;

    // Bright central horizon bloom behind the mosque base.
    canvas.drawCircle(
      Offset(w * 0.5, baseY),
      w * 0.22,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(w * 0.5, baseY),
          w * 0.22,
          [
            Color.fromARGB((165 + 25 * breath).round(), 245, 165, 255),
            const Color(0x66A128F0),
            const Color(0x00000000),
          ],
          const [0.0, 0.42, 1.0],
        ),
    );

    final path = Path()..moveTo(w * 0.16, baseY);
    path.lineTo(w * 0.18, h * 0.244);
    _addDome(path, cx: w * 0.212, baseY: h * 0.244, width: w * 0.042, height: h * 0.020);
    _addDome(path, cx: w * 0.262, baseY: h * 0.240, width: w * 0.046, height: h * 0.024);
    _addMinaret(path, cx: w * 0.304, baseY: h * 0.238, width: w * 0.018, topY: h * 0.136);
    _addDome(path, cx: w * 0.354, baseY: h * 0.234, width: w * 0.068, height: h * 0.036);
    _addDome(path, cx: w * 0.418, baseY: h * 0.230, width: w * 0.050, height: h * 0.026);
    _addDome(path, cx: w * 0.500, baseY: h * 0.226, width: w * 0.090, height: h * 0.048);
    _addDome(path, cx: w * 0.582, baseY: h * 0.230, width: w * 0.050, height: h * 0.026);
    _addDome(path, cx: w * 0.646, baseY: h * 0.234, width: w * 0.068, height: h * 0.036);
    _addMinaret(path, cx: w * 0.696, baseY: h * 0.238, width: w * 0.018, topY: h * 0.136);
    _addDome(path, cx: w * 0.738, baseY: h * 0.240, width: w * 0.046, height: h * 0.024);
    _addDome(path, cx: w * 0.788, baseY: h * 0.244, width: w * 0.042, height: h * 0.020);
    path.lineTo(w * 0.84, baseY);
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, h * 0.13),
          Offset(w * 0.5, baseY),
          const [
            Color(0xFF1B053C),
            Color(0xFF100228),
            Color(0xFF0A011B),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..shader = ui.Gradient.radial(
          Offset(w * 0.5, h * 0.17),
          w * 0.36,
          const [
            Color(0xAAD992FF),
            Color(0x448228CE),
            Color(0x00180438),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Warm glowing arched mosque windows.
    final haloPaint = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5)
      ..color = const Color(0x88FF9E44);

    void drawWindow(double nx, double ny, double winW, double winH) {
      final cx = w * nx;
      final bottom = h * ny;
      final top = bottom - winH;
      final hw = winW * 0.5;

      final winPath = Path()
        ..moveTo(cx - hw, bottom)
        ..lineTo(cx - hw, top + winH * 0.42)
        ..quadraticBezierTo(cx - hw * 0.7, top + 1.2, cx, top)
        ..quadraticBezierTo(cx + hw * 0.7, top + 1.2, cx + hw, top + winH * 0.42)
        ..lineTo(cx + hw, bottom)
        ..close();

      canvas.drawPath(winPath, haloPaint);
      canvas.drawPath(
        winPath,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx, top),
            Offset(cx, bottom),
            const [
              Color(0xFFFFF6CC),
              Color(0xFFFFC166),
              Color(0xFFE86E34),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }

    const windows = [
      (0.256, 0.258, 0.006, 0.011),
      (0.268, 0.258, 0.006, 0.011),
      (0.342, 0.258, 0.008, 0.014),
      (0.354, 0.258, 0.009, 0.016),
      (0.366, 0.258, 0.008, 0.014),
      (0.412, 0.258, 0.007, 0.013),
      (0.426, 0.258, 0.007, 0.013),
      (0.482, 0.258, 0.008, 0.014),
      (0.500, 0.258, 0.011, 0.018),
      (0.518, 0.258, 0.008, 0.014),
      (0.574, 0.258, 0.007, 0.013),
      (0.588, 0.258, 0.007, 0.013),
      (0.634, 0.258, 0.008, 0.014),
      (0.646, 0.258, 0.009, 0.016),
      (0.658, 0.258, 0.008, 0.014),
      (0.732, 0.258, 0.006, 0.011),
      (0.744, 0.258, 0.006, 0.011),
      (0.304, 0.194, 0.005, 0.010),
      (0.696, 0.194, 0.005, 0.010),
    ];
    for (final win in windows) {
      drawWindow(win.$1, win.$2, w * win.$3, h * win.$4);
    }
  }

  void _addDome(
    Path path, {
    required double cx,
    required double baseY,
    required double width,
    required double height,
  }) {
    final hw = width * 0.5;
    final tipY = baseY - height;
    path
      ..lineTo(cx - hw, baseY)
      ..cubicTo(
        cx - hw * 1.08,
        baseY - height * 0.45,
        cx - hw * 0.52,
        baseY - height * 0.82,
        cx,
        tipY,
      )
      ..lineTo(cx, tipY - height * 0.20)
      ..lineTo(cx, tipY)
      ..cubicTo(
        cx + hw * 0.52,
        baseY - height * 0.82,
        cx + hw * 1.08,
        baseY - height * 0.45,
        cx + hw,
        baseY,
      );
  }

  void _addMinaret(
    Path path, {
    required double cx,
    required double baseY,
    required double width,
    required double topY,
  }) {
    final hw = width * 0.5;
    final balcony1 = ui.lerpDouble(baseY, topY, 0.44)!;
    final balcony2 = ui.lerpDouble(baseY, topY, 0.74)!;
    final capBase = ui.lerpDouble(baseY, topY, 0.84)!;

    path
      ..lineTo(cx - hw, baseY)
      ..lineTo(cx - hw * 0.90, balcony1)
      ..lineTo(cx - hw * 1.30, balcony1)
      ..lineTo(cx - hw * 1.30, balcony1 - 2.0)
      ..lineTo(cx - hw * 0.84, balcony1 - 2.0)
      ..lineTo(cx - hw * 0.76, balcony2)
      ..lineTo(cx - hw * 1.15, balcony2)
      ..lineTo(cx - hw * 1.15, balcony2 - 1.8)
      ..lineTo(cx - hw * 0.70, balcony2 - 1.8)
      ..lineTo(cx - hw * 0.66, capBase)
      ..quadraticBezierTo(cx - hw * 0.75, capBase - 3.5, cx, topY)
      ..lineTo(cx, topY - 5)
      ..lineTo(cx, topY)
      ..quadraticBezierTo(cx + hw * 0.75, capBase - 3.5, cx + hw * 0.66, capBase)
      ..lineTo(cx + hw * 0.70, balcony2 - 1.8)
      ..lineTo(cx + hw * 1.15, balcony2 - 1.8)
      ..lineTo(cx + hw * 1.15, balcony2)
      ..lineTo(cx + hw * 0.76, balcony2)
      ..lineTo(cx + hw * 0.84, balcony1 - 2.0)
      ..lineTo(cx + hw * 1.30, balcony1 - 2.0)
      ..lineTo(cx + hw * 1.30, balcony1)
      ..lineTo(cx + hw * 0.90, balcony1)
      ..lineTo(cx + hw, baseY);
  }

  void _paintClouds(Canvas canvas, Size size, double twoPiT) {
    final w = size.width;
    final h = size.height;
    final drift = math.sin(twoPiT) * w * 0.008;

    const puffs = [
      (0.02, 0.21, 0.14, false),
      (0.12, 0.23, 0.12, false),
      (0.22, 0.25, 0.10, false),
      (0.98, 0.21, 0.14, true),
      (0.88, 0.23, 0.12, true),
      (0.78, 0.25, 0.10, true),
      // Bottom corner clouds peeking below the quote card.
      (0.06, 0.99, 0.15, false),
      (0.22, 1.00, 0.13, false),
      (0.78, 1.00, 0.13, true),
      (0.94, 0.99, 0.15, true),
    ];

    for (final p in puffs) {
      final center = Offset(w * p.$1 + (p.$4 ? -drift : drift), h * p.$2);
      final r = w * p.$3;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.18)
          ..shader = ui.Gradient.radial(
            center - Offset(0, r * 0.34),
            r * 1.18,
            const [
              Color(0xD88D2CE8),
              Color(0xEA4E1094),
              Color(0xF519033A),
            ],
            const [0.0, 0.50, 1.0],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProgressBackdropPainter oldDelegate) => false;
}

class _ProgressStar {
  const _ProgressStar({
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
