import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the cosmic night sky, upper-left glowing crescent moon,
/// right-offset mosque silhouette with warm windows, and edge purple clouds
/// matching `Chlender.png`.
class CalendarBackdropPainter extends CustomPainter {
  CalendarBackdropPainter({required Animation<double> ambientAnimation})
      : _ambientAnimation = ambientAnimation,
        _stars = _generateStars(),
        super(repaint: ambientAnimation);

  final Animation<double> _ambientAnimation;
  final List<_CalendarStar> _stars;

  static List<_CalendarStar> _generateStars() {
    final rng = math.Random(47109);
    const palette = [
      Color(0xFFFFFFFF),
      Color(0xFFF3D4FF),
      Color(0xFFD69EFF),
      Color(0xFFFFDDF2),
    ];

    return List<_CalendarStar>.generate(165, (i) {
      return _CalendarStar(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.38 + rng.nextDouble() * 0.85,
        baseAlpha: 0.25 + rng.nextDouble() * 0.68,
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
    final moonCenter = Offset(w * 0.260, h * 0.095);

    // 1. Deep cosmic night sky.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(w * 0.45, h * 0.14),
          size.longestSide * 0.85,
          const [
            Color(0xFF330A6C),
            Color(0xFF1A0442),
            Color(0xFF0C0123),
            Color(0xFF060014),
          ],
          const [0.0, 0.28, 0.64, 1.0],
        ),
    );

    // Upper-right diagonal cosmic nebula streak.
    final streak = Path()
      ..moveTo(w * 0.48, h * 0.18)
      ..lineTo(w * 1.05, -h * 0.02)
      ..lineTo(w * 1.08, h * 0.10)
      ..lineTo(w * 0.58, h * 0.24)
      ..close();
    canvas.drawPath(
      streak,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.06)
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, h * 0.20),
          Offset(w, h * 0.02),
          const [
            Color(0x00521299),
            Color(0x369C34FF),
            Color(0x165E14B2),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // 2. Twinkling stars.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final s in _stars) {
      final twinkle = 0.62 + 0.38 * math.sin(twoPiT * s.harmonic + s.phase);
      dotPaint.color = s.color.withValues(
        alpha: (s.baseAlpha * twinkle).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(s.nx * w, s.ny * h), s.radius, dotPaint);
    }

    // 3. Upper-left-center glowing crescent moon.
    _paintCrescentMoon(canvas, size, moonCenter, breath);

    // 4. Grand mosque silhouette offset slightly right of center.
    _paintMosqueSilhouette(canvas, size, breath);

    // 5. Drifting purple side clouds framing the horizon.
    _paintClouds(canvas, size, twoPiT);
  }

  void _paintCrescentMoon(
    Canvas canvas,
    Size size,
    Offset center,
    double breath,
  ) {
    final r = math.min(size.width * 0.088, size.height * 0.052);

    canvas.drawCircle(
      center,
      r * (1.9 + 0.08 * breath),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * (1.9 + 0.08 * breath),
          [
            Color.fromARGB((145 + 28 * breath).round(), 220, 148, 255),
            const Color(0x669222EB),
            const Color(0x00000000),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    final outer = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(r * 0.32, -r * 0.32),
          radius: r * 0.84,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);

    canvas.drawPath(
      crescent,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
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
    final baseY = h * 0.168;

    // Warm violet-magenta glow behind the central dome.
    canvas.drawCircle(
      Offset(w * 0.52, baseY),
      w * 0.20,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(w * 0.52, baseY),
          w * 0.20,
          [
            Color.fromARGB((150 + 24 * breath).round(), 240, 160, 255),
            const Color(0x55A128F0),
            const Color(0x00000000),
          ],
          const [0.0, 0.44, 1.0],
        ),
    );

    final path = Path()..moveTo(w * 0.31, baseY);
    path.lineTo(w * 0.33, h * 0.145);
    _addDome(path, cx: w * 0.358, baseY: h * 0.145, width: w * 0.040, height: h * 0.018);
    _addMinaret(path, cx: w * 0.394, baseY: h * 0.142, width: w * 0.016, topY: h * 0.095);
    _addDome(path, cx: w * 0.434, baseY: h * 0.138, width: w * 0.056, height: h * 0.028);
    _addDome(path, cx: w * 0.518, baseY: h * 0.134, width: w * 0.092, height: h * 0.048);
    _addDome(path, cx: w * 0.606, baseY: h * 0.138, width: w * 0.058, height: h * 0.030);
    _addMinaret(path, cx: w * 0.678, baseY: h * 0.144, width: w * 0.018, topY: h * 0.068);
    _addDome(path, cx: w * 0.708, baseY: h * 0.146, width: w * 0.042, height: h * 0.020);
    _addMinaret(path, cx: w * 0.738, baseY: h * 0.146, width: w * 0.020, topY: h * 0.052);
    _addDome(path, cx: w * 0.778, baseY: h * 0.150, width: w * 0.042, height: h * 0.018);
    path.lineTo(w * 0.83, baseY);
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.55, h * 0.05),
          Offset(w * 0.55, baseY),
          const [
            Color(0xFF1D0540),
            Color(0xFF100228),
            Color(0xFF0A011B),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    final haloPaint = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
      ..color = const Color(0x88FF9E44);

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
              Color(0xFFFFF6CC),
              Color(0xFFFFC166),
              Color(0xFFE86E34),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }

    const windows = [
      (0.426, 0.158, 0.008, 0.013),
      (0.442, 0.158, 0.008, 0.013),
      (0.494, 0.158, 0.008, 0.014),
      (0.510, 0.158, 0.009, 0.015),
      (0.526, 0.158, 0.009, 0.015),
      (0.542, 0.158, 0.008, 0.014),
      (0.598, 0.158, 0.008, 0.013),
      (0.614, 0.158, 0.008, 0.013),
      (0.678, 0.112, 0.005, 0.009),
      (0.738, 0.102, 0.005, 0.009),
      (0.738, 0.128, 0.005, 0.009),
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
      (0.02, 0.145, 0.13, false),
      (0.11, 0.165, 0.11, false),
      (0.20, 0.180, 0.09, false),
      (0.98, 0.140, 0.13, true),
      (0.89, 0.160, 0.11, true),
      (0.80, 0.175, 0.09, true),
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
  bool shouldRepaint(covariant CalendarBackdropPainter oldDelegate) => false;
}

/// Paints the rising glowing bar chart + upward trend arrow inside the
/// `Great Progress!` sub-card matching `Chlender.png`.
class RisingBarsTrendPainter extends CustomPainter {
  const RisingBarsTrendPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final barPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w * 0.5, h * 0.3),
        Offset(w * 0.5, h),
        const [
          Color(0xFFF3D0FF),
          Color(0xFF9F4BFF),
        ],
      );

    final bars = [
      Rect.fromLTWH(w * 0.14, h * 0.68, w * 0.16, h * 0.26),
      Rect.fromLTWH(w * 0.38, h * 0.52, w * 0.16, h * 0.42),
      Rect.fromLTWH(w * 0.62, h * 0.34, w * 0.16, h * 0.60),
    ];
    for (final rect in bars) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        barPaint,
      );
    }

    // Glowing upward trend arrow.
    final arrowPath = Path()
      ..moveTo(w * 0.10, h * 0.56)
      ..quadraticBezierTo(w * 0.48, h * 0.42, w * 0.84, h * 0.14);

    canvas.drawPath(
      arrowPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0xAAE29EFF),
    );
    canvas.drawPath(
      arrowPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = Colors.white,
    );

    final head = Path()
      ..moveTo(w * 0.86, h * 0.12)
      ..lineTo(w * 0.68, h * 0.15)
      ..lineTo(w * 0.81, h * 0.30)
      ..close();
    canvas.drawPath(head, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant RisingBarsTrendPainter oldDelegate) => false;
}

/// Paints the twilight hills & dark palm tree silhouettes on the right side
/// of the Quranic quote card matching `Chlender.png`.
class QuotePalmLandscapePainter extends CustomPainter {
  const QuotePalmLandscapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft purple twilight glow behind the palm trees.
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.58),
      w * 0.28,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(w * 0.78, h * 0.58),
          w * 0.28,
          const [
            Color(0x55B85CFF),
            Color(0x226814B5),
            Color(0x00000000),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Distant twilight hills.
    final hill = Path()
      ..moveTo(w * 0.42, h)
      ..quadraticBezierTo(w * 0.64, h * 0.62, w * 0.82, h * 0.72)
      ..quadraticBezierTo(w * 0.92, h * 0.65, w, h * 0.58)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      hill,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.75, h * 0.58),
          Offset(w * 0.75, h),
          const [Color(0x883C0B72), Color(0xCC120329)],
        ),
    );

    // Palm tree silhouettes on the far right.
    final palmPaint = Paint()
      ..color = const Color(0xDC0D0122)
      ..strokeCap = StrokeCap.round;

    void drawPalm(Offset base, double height, double lean) {
      final top = Offset(base.dx + lean, base.dy - height);
      canvas.drawPath(
        Path()
          ..moveTo(base.dx - 2, base.dy)
          ..quadraticBezierTo(base.dx + lean * 0.3, base.dy - height * 0.5, top.dx, top.dy)
          ..lineTo(top.dx + 1.5, top.dy)
          ..quadraticBezierTo(base.dx + lean * 0.3 + 2, base.dy - height * 0.5, base.dx + 2.5, base.dy)
          ..close(),
        palmPaint,
      );

      for (final a in [-2.6, -2.0, -1.3, -0.5, 0.2, 0.8]) {
        final frondEnd = top + Offset(math.cos(a) * height * 0.42, math.sin(a) * height * 0.32 + 4);
        final frondCtrl = top + Offset(math.cos(a) * height * 0.22, math.sin(a) * height * 0.16 - 4);
        canvas.drawPath(
          Path()
            ..moveTo(top.dx, top.dy)
            ..quadraticBezierTo(frondCtrl.dx, frondCtrl.dy, frondEnd.dx, frondEnd.dy),
          palmPaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
      palmPaint.style = PaintingStyle.fill;
    }

    drawPalm(Offset(w * 0.84, h * 0.95), h * 0.54, -4);
    drawPalm(Offset(w * 0.92, h * 0.96), h * 0.68, -6);
    drawPalm(Offset(w * 0.97, h * 0.98), h * 0.46, 3);
  }

  @override
  bool shouldRepaint(covariant QuotePalmLandscapePainter oldDelegate) => false;
}

class _CalendarStar {
  const _CalendarStar({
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
