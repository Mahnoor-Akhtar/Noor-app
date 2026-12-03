import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the cosmic night sky, twinkling stars, upper-right glowing crescent
/// moon & illuminated mosque silhouette, bottom miniature mosque, and
/// golden-bordered scalloped Islamic lattice bottom corners matching
/// `form daily.png`.
class DailyPrayerBackdropPainter extends CustomPainter {
  DailyPrayerBackdropPainter({required Animation<double> ambientAnimation})
      : _ambientAnimation = ambientAnimation,
        _stars = _generateStars(),
        super(repaint: ambientAnimation);

  final Animation<double> _ambientAnimation;
  final List<_DailyStar> _stars;

  static List<_DailyStar> _generateStars() {
    final rng = math.Random(83157);
    const palette = [
      Color(0xFFFFFFFF),
      Color(0xFFF3D5FF),
      Color(0xFFD69EFF),
      Color(0xFFFFE6BF),
    ];

    return List<_DailyStar>.generate(165, (i) {
      return _DailyStar(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.36 + rng.nextDouble() * 0.85,
        baseAlpha: 0.24 + rng.nextDouble() * 0.68,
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
    final moonCenter = Offset(w * 0.752, h * 0.088);

    // 1. Deep purple cosmic sky focused around the upper-right moon & mosque.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(w * 0.70, h * 0.16),
          size.longestSide * 0.84,
          const [
            Color(0xFF340B6E),
            Color(0xFF1A0442),
            Color(0xFF0C0123),
            Color(0xFF060014),
          ],
          const [0.0, 0.28, 0.64, 1.0],
        ),
    );

    // Subtle cosmic nebula wash behind the upper-right horizon.
    final nebula = Path()
      ..moveTo(w * 0.38, h * 0.26)
      ..lineTo(w * 1.05, h * 0.03)
      ..lineTo(w * 1.08, h * 0.18)
      ..lineTo(w * 0.45, h * 0.33)
      ..close();
    canvas.drawPath(
      nebula,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.065)
        ..shader = ui.Gradient.linear(
          Offset(w * 0.42, h * 0.26),
          Offset(w, h * 0.08),
          const [
            Color(0x00521299),
            Color(0x369B34FF),
            Color(0x185F15B4),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // 2. Twinkling stars & upper-sky 4-point sparkles.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final s in _stars) {
      final twinkle = 0.60 + 0.40 * math.sin(twoPiT * s.harmonic + s.phase);
      dotPaint.color = s.color.withValues(
        alpha: (s.baseAlpha * twinkle).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(s.nx * w, s.ny * h), s.radius, dotPaint);
    }

    _paintFourPointStar(canvas, Offset(w * 0.352, h * 0.025), w * 0.015, twoPiT);
    _paintFourPointStar(
      canvas,
      Offset(w * 0.520, h * 0.095),
      w * 0.013,
      twoPiT + 1.4,
    );
    _paintFourPointStar(
      canvas,
      Offset(w * 0.908, h * 0.068),
      w * 0.011,
      twoPiT + 2.6,
    );

    // 3. Glowing warm-cream crescent moon in the upper right.
    _paintCrescentMoon(canvas, size, moonCenter, breath);

    // 4. Grand illuminated mosque silhouette & flanking clouds on upper right.
    _paintMosqueScene(canvas, size, twoPiT, breath);

    // 5. Miniature bottom mosque emblem and golden scalloped lattice corners.
    _paintBottomLatticeAndMosque(canvas, size);
  }

  void _paintFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    double phase,
  ) {
    final pulse = 0.78 + 0.22 * math.sin(phase);
    final r = radius * pulse;
    final cw = r * 0.07;

    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx + cw, center.dy - cw, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx + cw, center.dy + cw, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx - cw, center.dy + cw, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx - cw, center.dy - cw, center.dx, center.dy - r)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0xAAE2A8FF),
    );
    canvas.drawPath(path, Paint()..color = const Color(0xFFFBF2FF));
  }

  void _paintCrescentMoon(
    Canvas canvas,
    Size size,
    Offset center,
    double breath,
  ) {
    final r = math.min(size.width * 0.088, size.height * 0.048);

    canvas.drawCircle(
      center,
      r * (2.0 + 0.08 * breath),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * (2.0 + 0.08 * breath),
          [
            Color.fromARGB((148 + 26 * breath).round(), 255, 226, 178),
            const Color(0x66A832F0),
            const Color(0x00000000),
          ],
          const [0.0, 0.44, 1.0],
        ),
    );

    final outer = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(r * 0.30, -r * 0.30),
          radius: r * 0.84,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);

    canvas.drawPath(
      crescent,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..color = const Color(0xBBFFE6BE),
    );
    canvas.drawPath(
      crescent,
      Paint()
        ..shader = ui.Gradient.radial(
          center + Offset(-r * 0.28, r * 0.28),
          r * 1.45,
          const [
            Color(0xFFFFFCF2),
            Color(0xFFFFE5B8),
            Color(0xFFD6A8F0),
          ],
          const [0.0, 0.58, 1.0],
        ),
    );
  }

  void _paintMosqueScene(
    Canvas canvas,
    Size size,
    double twoPiT,
    double breath,
  ) {
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.258;
    final drift = math.sin(twoPiT) * w * 0.008;

    // Soft purple clouds behind and beside the mosque domes.
    void paintCloud(Offset center, double rx, double ry, int alpha) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(1.0, ry / rx);
      canvas.drawCircle(
        Offset.zero,
        rx,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, rx * 0.28)
          ..color = Color.fromARGB(alpha, 118, 36, 206),
      );
      canvas.restore();
    }

    paintCloud(Offset(w * 0.58 + drift, baseY - h * 0.030), w * 0.14, h * 0.030, 120);
    paintCloud(Offset(w * 0.76 - drift, baseY - h * 0.042), w * 0.18, h * 0.034, 130);
    paintCloud(Offset(w * 0.94 + drift, baseY - h * 0.028), w * 0.14, h * 0.028, 125);

    // Warm golden-magenta portal glow behind the central dome.
    canvas.drawCircle(
      Offset(w * 0.74, baseY - h * 0.015),
      w * 0.18,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(w * 0.74, baseY - h * 0.015),
          w * 0.18,
          [
            Color.fromARGB((150 + 24 * breath).round(), 255, 198, 138),
            const Color(0x55A82EF0),
            const Color(0x00000000),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    final path = Path()..moveTo(w * 0.50, baseY);
    path.lineTo(w * 0.52, h * 0.244);
    _addDome(path, cx: w * 0.548, baseY: h * 0.242, width: w * 0.036, height: h * 0.016);
    _addMinaret(path, cx: w * 0.608, baseY: h * 0.236, width: w * 0.019, topY: h * 0.128);
    _addDome(path, cx: w * 0.664, baseY: h * 0.228, width: w * 0.056, height: h * 0.026);
    _addDome(path, cx: w * 0.746, baseY: h * 0.222, width: w * 0.098, height: h * 0.050);
    _addDome(path, cx: w * 0.826, baseY: h * 0.228, width: w * 0.056, height: h * 0.026);
    _addMinaret(path, cx: w * 0.882, baseY: h * 0.236, width: w * 0.020, topY: h * 0.118);
    _addDome(path, cx: w * 0.942, baseY: h * 0.242, width: w * 0.038, height: h * 0.016);
    path.lineTo(w * 1.02, baseY);
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.74, h * 0.11),
          Offset(w * 0.74, baseY),
          const [
            Color(0xFF1F0644),
            Color(0xFF11022A),
            Color(0xFF0A011C),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Soft golden silhouette rim light on the main dome & minarets.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..shader = ui.Gradient.linear(
          Offset(w * 0.74, h * 0.12),
          Offset(w * 0.74, baseY),
          const [
            Color(0x66FFE2A8),
            Color(0x22BA74FF),
            Color(0x00000000),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    final haloPaint = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
      ..color = const Color(0x8CFFAE52);

    void drawWindow(double nx, double ny, double winW, double winH) {
      final cx = w * nx;
      final bottom = h * ny;
      final top = bottom - winH;
      final hw = winW * 0.5;

      final winPath = Path()
        ..moveTo(cx - hw, bottom)
        ..lineTo(cx - hw, top + winH * 0.42)
        ..quadraticBezierTo(cx - hw * 0.7, top + 1.0, cx, top)
        ..quadraticBezierTo(cx + hw * 0.7, top + 1.0, cx + hw, top + winH * 0.42)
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
              Color(0xFFFFF8D4),
              Color(0xFFFFC36A),
              Color(0xFFE86F35),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }

    const windows = [
      (0.608, 0.172, 0.006, 0.011),
      (0.608, 0.200, 0.006, 0.011),
      (0.652, 0.246, 0.008, 0.014),
      (0.672, 0.246, 0.008, 0.014),
      (0.718, 0.248, 0.009, 0.015),
      (0.746, 0.250, 0.018, 0.022),
      (0.774, 0.248, 0.009, 0.015),
      (0.818, 0.246, 0.008, 0.014),
      (0.838, 0.246, 0.008, 0.014),
      (0.882, 0.165, 0.006, 0.011),
      (0.882, 0.195, 0.006, 0.011),
    ];
    for (final win in windows) {
      drawWindow(win.$1, win.$2, w * win.$3, h * win.$4);
    }

    // Gentle glowing mosque horizon mist line.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.46, baseY - 2, w * 0.54, 16),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.74, baseY - 2),
          Offset(w * 0.74, baseY + 14),
          const [
            Color(0x489A4BFF),
            Color(0x0010022A),
          ],
        ),
    );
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
      ..lineTo(cx, tipY - height * 0.22)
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
      ..lineTo(cx - hw * 1.32, balcony1)
      ..lineTo(cx - hw * 1.32, balcony1 - 2.0)
      ..lineTo(cx - hw * 0.84, balcony1 - 2.0)
      ..lineTo(cx - hw * 0.76, balcony2)
      ..lineTo(cx - hw * 1.16, balcony2)
      ..lineTo(cx - hw * 1.16, balcony2 - 1.8)
      ..lineTo(cx - hw * 0.70, balcony2 - 1.8)
      ..lineTo(cx - hw * 0.66, capBase)
      ..quadraticBezierTo(cx - hw * 0.75, capBase - 3.5, cx, topY)
      ..lineTo(cx, topY - 5)
      ..lineTo(cx, topY)
      ..quadraticBezierTo(cx + hw * 0.75, capBase - 3.5, cx + hw * 0.66, capBase)
      ..lineTo(cx + hw * 0.70, balcony2 - 1.8)
      ..lineTo(cx + hw * 1.16, balcony2 - 1.8)
      ..lineTo(cx + hw * 1.16, balcony2)
      ..lineTo(cx + hw * 0.76, balcony2)
      ..lineTo(cx + hw * 0.84, balcony1 - 2.0)
      ..lineTo(cx + hw * 1.32, balcony1 - 2.0)
      ..lineTo(cx + hw * 1.32, balcony1)
      ..lineTo(cx + hw * 0.90, balcony1)
      ..lineTo(cx + hw, baseY);
  }

  void _paintBottomLatticeAndMosque(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Miniature glowing purple mosque centered above the bottom border.
    final mBaseY = h * 0.922;
    final miniMosque = Path()..moveTo(w * 0.435, mBaseY);
    _addMinaret(
      miniMosque,
      cx: w * 0.448,
      baseY: mBaseY - 2,
      width: w * 0.008,
      topY: mBaseY - h * 0.022,
    );
    _addDome(
      miniMosque,
      cx: w * 0.474,
      baseY: mBaseY - 2,
      width: w * 0.022,
      height: h * 0.011,
    );
    _addDome(
      miniMosque,
      cx: w * 0.500,
      baseY: mBaseY - 3,
      width: w * 0.036,
      height: h * 0.022,
    );
    _addDome(
      miniMosque,
      cx: w * 0.526,
      baseY: mBaseY - 2,
      width: w * 0.022,
      height: h * 0.011,
    );
    _addMinaret(
      miniMosque,
      cx: w * 0.552,
      baseY: mBaseY - 2,
      width: w * 0.008,
      topY: mBaseY - h * 0.022,
    );
    miniMosque
      ..lineTo(w * 0.565, mBaseY)
      ..close();

    canvas.drawPath(
      miniMosque,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
        ..color = const Color(0x889E3DFF),
    );
    canvas.drawPath(
      miniMosque,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, mBaseY - h * 0.025),
          Offset(w * 0.5, mBaseY),
          const [
            Color(0xFFBA68FF),
            Color(0xFF6B1EC2),
          ],
        ),
    );

    // Bottom scalloped golden Islamic arch border corners with geometric lattice.
    final bottomBorder = Path()
      ..moveTo(0, h * 0.902)
      ..quadraticBezierTo(w * 0.13, h * 0.904, w * 0.22, h * 0.955)
      ..quadraticBezierTo(w * 0.30, h * 0.996, w * 0.40, h * 0.998)
      ..lineTo(w * 0.60, h * 0.998)
      ..quadraticBezierTo(w * 0.70, h * 0.996, w * 0.78, h * 0.955)
      ..quadraticBezierTo(w * 0.87, h * 0.904, w, h * 0.902);

    final bottomFill = Path.from(bottomBorder)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.save();
    canvas.clipPath(bottomFill);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.895, w, h * 0.11),
      Paint()..color = const Color(0x6B1C063D),
    );

    final latticePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = const Color(0x36D7A4FF);
    const step = 16.0;
    for (double x = -step; x <= w + step; x += step) {
      for (double y = h * 0.895; y <= h + step; y += step) {
        canvas.drawCircle(Offset(x, y), step * 0.48, latticePaint);
        canvas.drawCircle(
          Offset(x + step * 0.5, y + step * 0.5),
          step * 0.48,
          latticePaint,
        );
      }
    }
    canvas.restore();

    canvas.drawPath(
      bottomBorder,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0x55E5AE6A),
    );
    canvas.drawPath(
      bottomBorder,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.45
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(w, 0),
          const [
            Color(0xFFE7B674),
            Color(0xFFA758D4),
            Color(0x00000000),
            Color(0xFFA758D4),
            Color(0xFFE7B674),
          ],
          const [0.0, 0.28, 0.50, 0.72, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant DailyPrayerBackdropPainter oldDelegate) => false;
}

class _DailyStar {
  const _DailyStar({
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
