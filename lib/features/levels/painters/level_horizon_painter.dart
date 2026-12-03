import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Paints the persistent upper cosmic sanctuary that keeps **Level 10**
/// (the glowing treasure chest, mosque silhouette, hanging lanterns, and light
/// rays) visible in the distance above from the very start, subtly scaling
/// closer (`0.74x -> 1.0x`) as the user scrolls upward toward Level 10.
class LevelHorizonPainter extends CustomPainter {
  LevelHorizonPainter({
    required this.horizonHeight,
    required Animation<double> ambientAnimation,
    required ValueListenable<double> proximityListenable,
  })  : _ambientAnimation = ambientAnimation,
        _proximityListenable = proximityListenable,
        _stars = _generateUpperStars(),
        super(
          repaint: Listenable.merge([ambientAnimation, proximityListenable]),
        );

  final double horizonHeight;
  final Animation<double> _ambientAnimation;
  final ValueListenable<double> _proximityListenable;
  final List<_HorizonStar> _stars;

  static List<_HorizonStar> _generateUpperStars() {
    final rng = math.Random(84217);
    return List<_HorizonStar>.generate(75, (i) {
      return _HorizonStar(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.40 + rng.nextDouble() * 0.85,
        baseAlpha: 0.30 + rng.nextDouble() * 0.65,
        phase: rng.nextDouble() * math.pi * 2.0,
        harmonic: 1 + (i % 3),
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final hz = horizonHeight;
    final t = _ambientAnimation.value;
    final twoPiT = t * 2.0 * math.pi;
    final breath = 0.5 + 0.5 * math.sin(twoPiT * 2.0);
    final proximity = _proximityListenable.value.clamp(0.0, 1.0);

    // Subtle depth parallax: distant goal at bottom (0.76x) -> full scale at top (1.0x).
    final chestScale = ui.lerpDouble(0.76, 1.00, proximity)!;
    final mosqueScale = ui.lerpDouble(0.88, 1.00, proximity)!;

    final chestCenter = Offset(w * 0.5, hz * 0.60);
    final platformCenter = Offset(w * 0.5, hz * 0.86);

    // 1. Upper cosmic sky radial glow behind the Level 10 sanctuary.
    canvas.drawCircle(
      chestCenter,
      w * 0.72,
      Paint()
        ..shader = ui.Gradient.radial(
          chestCenter,
          w * 0.72,
          const [
            Color(0xAA3A097A),
            Color(0x5522044E),
            Color(0x0009001A),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    // Twinkling upper sky stars & 4-point hero flares.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final s in _stars) {
      final twinkle = 0.60 + 0.40 * math.sin(twoPiT * s.harmonic + s.phase);
      dotPaint.color = const Color(0xFFF6E2FF)
          .withValues(alpha: (s.baseAlpha * twinkle).clamp(0.0, 1.0));
      canvas.drawCircle(
        Offset(s.nx * w, s.ny * hz * 0.92),
        s.radius,
        dotPaint,
      );
    }
    _paintHeroFlare(canvas, Offset(w * 0.53, hz * 0.14), w * 0.011, twoPiT);
    _paintHeroFlare(canvas, Offset(w * 0.25, hz * 0.36), w * 0.012, twoPiT + 1.4);
    _paintHeroFlare(canvas, Offset(w * 0.76, hz * 0.40), w * 0.011, twoPiT + 2.8);

    // 2. Strong breathing purple light rays behind Level 10 treasure chest.
    _paintChestRays(canvas, size, chestCenter, breath, proximity);

    // 3. Distant Islamic mosque silhouette (scales gently closer as you ascend).
    canvas.save();
    canvas.translate(w * 0.5, hz * 0.88);
    canvas.scale(mosqueScale);
    canvas.translate(-w * 0.5, -hz * 0.88);
    _paintMosqueSilhouette(canvas, size, chestCenter);
    canvas.restore();

    // 4. Upper-left and right hanging ornate lanterns.
    _paintHangingLantern(
      canvas,
      w: w,
      cx: w * 0.095,
      chainStartY: hz * 0.25,
      domeTopY: hz * 0.45,
      glassTopY: hz * 0.56,
      glassBottomY: hz * 0.77,
      finialBottomY: hz * 0.87,
      isLeft: true,
    );
    _paintHangingLantern(
      canvas,
      w: w,
      cx: w * 0.918,
      chainStartY: hz * 0.25,
      domeTopY: hz * 0.54,
      glassTopY: hz * 0.65,
      glassBottomY: hz * 0.86,
      finialBottomY: hz * 0.96,
      isLeft: false,
    );

    // 5. Glowing concentric platform rings beneath Level 10 treasure chest.
    _paintChestPlatform(
      canvas,
      center: platformCenter,
      rx: math.min(w * 0.165, 76.0) * chestScale,
      ry: math.min(w * 0.042, 19.0) * chestScale,
      breath: breath,
    );

    // 6. Level 10 glowing purple & gold treasure chest (non-rotating).
    canvas.save();
    canvas.translate(chestCenter.dx, platformCenter.dy);
    canvas.scale(chestScale);
    canvas.translate(-chestCenter.dx, -platformCenter.dy);
    _paintTreasureChest(canvas, size, chestCenter, breath, proximity);
    canvas.restore();
  }

  void _paintHeroFlare(
    Canvas canvas,
    Offset center,
    double radius,
    double phase,
  ) {
    final pulse = 0.78 + 0.22 * math.sin(phase);
    final r = radius * pulse;
    final cw = r * 0.07;

    canvas.drawCircle(
      center,
      r * 1.3,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * 1.3,
          [
            Color.fromARGB((180 * pulse).round(), 255, 224, 255),
            Color.fromARGB((90 * pulse).round(), 202, 102, 255),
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
        ..color = Colors.white.withValues(alpha: 0.94 * pulse),
    );
  }

  void _paintChestRays(
    Canvas canvas,
    Size size,
    Offset origin,
    double breath,
    double proximity,
  ) {
    final w = size.width;
    final hz = horizonHeight;
    final intensity = 0.82 + 0.18 * proximity;

    canvas.drawCircle(
      origin,
      w * (0.32 + 0.03 * breath) * intensity,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          origin,
          w * (0.32 + 0.03 * breath) * intensity,
          [
            Color.fromARGB((195 + 36 * breath).round(), 218, 118, 255),
            Color.fromARGB((115 + 24 * breath).round(), 148, 30, 238),
            const Color(0x003B0478),
          ],
          const [0.0, 0.42, 1.0],
        ),
    );

    const rayAngles = [
      -1.22,
      -1.00,
      -0.78,
      -0.56,
      -0.36,
      -0.18,
      0.0,
      0.18,
      0.36,
      0.56,
      0.78,
      1.00,
      1.22,
    ];
    for (var i = 0; i < rayAngles.length; i++) {
      final a = rayAngles[i] - math.pi / 2;
      final rayLen = hz * (0.60 + (i % 3) * 0.08 + 0.04 * breath);
      final halfSpan = i.isEven ? 0.064 : 0.035;
      final tipX = origin.dx + math.cos(a) * rayLen;
      final tipY = origin.dy + math.sin(a) * rayLen;

      final rayPath = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(
          origin.dx + math.cos(a - halfSpan) * rayLen,
          origin.dy + math.sin(a - halfSpan) * rayLen,
        )
        ..lineTo(
          origin.dx + math.cos(a + halfSpan) * rayLen,
          origin.dy + math.sin(a + halfSpan) * rayLen,
        )
        ..close();

      final alpha =
          ((i.isEven ? 112 : 68) * (0.80 + 0.20 * breath) * intensity)
              .round()
              .clamp(0, 255);
      canvas.drawPath(
        rayPath,
        Paint()
          ..blendMode = BlendMode.plus
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.015)
          ..shader = ui.Gradient.linear(
            origin,
            Offset(tipX, tipY),
            [
              Color.fromARGB(alpha, 240, 166, 255),
              const Color(0x008A2BE2),
            ],
          ),
      );
    }
  }

  void _paintMosqueSilhouette(Canvas canvas, Size size, Offset chestFocus) {
    final w = size.width;
    final hz = horizonHeight;
    final baseY = hz * 0.88;

    final path = Path()..moveTo(w * 0.19, baseY);
    path.lineTo(w * 0.21, hz * 0.76);
    _addDome(path, cx: w * 0.232, baseY: hz * 0.76, width: w * 0.032, height: hz * 0.06);
    _addMinaret(path, cx: w * 0.255, baseY: hz * 0.76, width: w * 0.015, topY: hz * 0.54);
    _addDome(path, cx: w * 0.285, baseY: hz * 0.75, width: w * 0.038, height: hz * 0.07);
    _addDome(path, cx: w * 0.345, baseY: hz * 0.74, width: w * 0.068, height: hz * 0.14);
    _addMinaret(path, cx: w * 0.398, baseY: hz * 0.73, width: w * 0.018, topY: hz * 0.40);
    _addDome(path, cx: w * 0.440, baseY: hz * 0.72, width: w * 0.052, height: hz * 0.11);
    _addDome(path, cx: w * 0.500, baseY: hz * 0.71, width: w * 0.082, height: hz * 0.17);
    _addDome(path, cx: w * 0.560, baseY: hz * 0.72, width: w * 0.052, height: hz * 0.11);
    _addMinaret(path, cx: w * 0.602, baseY: hz * 0.73, width: w * 0.018, topY: hz * 0.44);
    _addDome(path, cx: w * 0.640, baseY: hz * 0.74, width: w * 0.050, height: hz * 0.11);
    _addMinaret(path, cx: w * 0.684, baseY: hz * 0.74, width: w * 0.022, topY: hz * 0.34);
    _addDome(path, cx: w * 0.728, baseY: hz * 0.75, width: w * 0.048, height: hz * 0.10);
    _addMinaret(path, cx: w * 0.768, baseY: hz * 0.76, width: w * 0.015, topY: hz * 0.52);
    _addDome(path, cx: w * 0.798, baseY: hz * 0.77, width: w * 0.034, height: hz * 0.06);
    path.lineTo(w * 0.83, baseY);
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, hz * 0.32),
          Offset(w * 0.5, baseY),
          const [
            Color(0xFF1A053A),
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
        ..strokeWidth = 1.0
        ..shader = ui.Gradient.radial(
          chestFocus,
          w * 0.36,
          const [
            Color(0x88D084FF),
            Color(0x337822C4),
            Color(0x00180438),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    final haloPaint = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5)
      ..color = const Color(0x88FF9E44);

    void drawWindow(double nx, double yFrac, double winW, double winH) {
      final cx = w * nx;
      final bottom = hz * yFrac;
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
      (0.285, 0.82, 0.006, 0.038),
      (0.333, 0.82, 0.008, 0.048),
      (0.346, 0.82, 0.009, 0.054),
      (0.359, 0.82, 0.008, 0.048),
      (0.415, 0.82, 0.007, 0.044),
      (0.428, 0.82, 0.007, 0.044),
      (0.628, 0.82, 0.007, 0.044),
      (0.641, 0.82, 0.007, 0.044),
      (0.716, 0.82, 0.008, 0.048),
      (0.728, 0.82, 0.009, 0.054),
      (0.740, 0.82, 0.008, 0.048),
      (0.798, 0.82, 0.006, 0.038),
      (0.398, 0.55, 0.005, 0.032),
      (0.684, 0.50, 0.005, 0.032),
      (0.684, 0.62, 0.005, 0.032),
    ];
    for (final win in windows) {
      drawWindow(win.$1, win.$2, w * win.$3, hz * win.$4);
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

  void _paintHangingLantern(
    Canvas canvas, {
    required double w,
    required double cx,
    required double chainStartY,
    required double domeTopY,
    required double glassTopY,
    required double glassBottomY,
    required double finialBottomY,
    required bool isLeft,
  }) {
    final bodyW = w * 0.084;
    final topRingY = domeTopY - 5;
    final glowCenter = Offset(cx, (glassTopY + glassBottomY) * 0.5);

    canvas.drawCircle(
      glowCenter,
      w * 0.125,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          glowCenter,
          w * 0.125,
          const [
            Color(0x99FFBE72),
            Color(0x44E8704A),
            Color(0x00400860),
          ],
          const [0.0, 0.42, 1.0],
        ),
    );

    final chainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = const Color(0xFFD89F8A);
    for (var y = chainStartY; y < topRingY - 3; y += 5.2) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, y + 2.5), width: 2.6, height: 4.6),
        chainPaint,
      );
    }
    canvas.drawCircle(
      Offset(cx, topRingY),
      3.0,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFFF3BF99),
    );

    final domePath = Path()
      ..moveTo(cx - bodyW * 0.52, glassTopY)
      ..cubicTo(
        cx - bodyW * 0.52,
        glassTopY - (glassTopY - domeTopY) * 0.55,
        cx - bodyW * 0.16,
        domeTopY + 3,
        cx,
        domeTopY - 3,
      )
      ..cubicTo(
        cx + bodyW * 0.16,
        domeTopY + 3,
        cx + bodyW * 0.52,
        glassTopY - (glassTopY - domeTopY) * 0.55,
        cx + bodyW * 0.52,
        glassTopY,
      )
      ..close();

    canvas.drawPath(
      domePath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx - bodyW * 0.5, domeTopY),
          Offset(cx + bodyW * 0.5, glassTopY),
          [
            isLeft ? const Color(0xFF8C4C6A) : const Color(0xFFE09F83),
            const Color(0xFFBC747A),
            isLeft ? const Color(0xFFE09F83) : const Color(0xFF7D3C5E),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    final glassPath = Path()
      ..moveTo(cx - bodyW * 0.48, glassTopY + 2)
      ..lineTo(cx + bodyW * 0.48, glassTopY + 2)
      ..lineTo(cx + bodyW * 0.42, glassBottomY)
      ..lineTo(cx - bodyW * 0.42, glassBottomY)
      ..close();

    canvas.drawPath(
      glassPath,
      Paint()
        ..shader = ui.Gradient.radial(
          glowCenter,
          bodyW * 0.65,
          const [
            Color(0xFFFFFDF0),
            Color(0xFFFFD885),
            Color(0xFFF39356),
            Color(0xFF9C425E),
          ],
          const [0.0, 0.32, 0.68, 1.0],
        ),
    );

    final framePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..color = const Color(0xFF5D264A);
    canvas.drawPath(glassPath, framePaint);

    for (final frac in [-0.20, 0.20]) {
      final mx = cx + bodyW * frac;
      canvas.drawLine(
        Offset(mx, glassTopY + 2),
        Offset(mx * 0.996 + cx * 0.004, glassBottomY),
        framePaint,
      );
    }

    final basePath = Path()
      ..moveTo(cx - bodyW * 0.44, glassBottomY)
      ..lineTo(cx + bodyW * 0.44, glassBottomY)
      ..lineTo(
        cx + bodyW * 0.12,
        glassBottomY + (finialBottomY - glassBottomY) * 0.55,
      )
      ..lineTo(cx, finialBottomY)
      ..lineTo(
        cx - bodyW * 0.12,
        glassBottomY + (finialBottomY - glassBottomY) * 0.55,
      )
      ..close();

    canvas.drawPath(
      basePath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx - bodyW * 0.4, glassBottomY),
          Offset(cx + bodyW * 0.4, finialBottomY),
          const [
            Color(0xFF7D3B5B),
            Color(0xFFD59283),
            Color(0xFF5D264A),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );
  }

  void _paintChestPlatform(
    Canvas canvas, {
    required Offset center,
    required double rx,
    required double ry,
    required double breath,
  }) {
    for (final factor in [1.0, 0.74, 0.48]) {
      final rect = Rect.fromCenter(
        center: center,
        width: rx * 2.0 * factor,
        height: ry * 2.0 * factor,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0 * factor + 1.0
          ..blendMode = BlendMode.plus
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
          ..color = Color.fromARGB(
            ((150 + 45 * breath) * factor).round().clamp(0, 255),
            210,
            105,
            255,
          ),
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35
          ..color = const Color(0xE8F6D4FF),
      );
    }

    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 0.92, height: ry * 0.92),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          rx * 0.48,
          [
            Color.fromARGB((165 + 40 * breath).round(), 248, 210, 255),
            const Color(0x44A22CF5),
            const Color(0x00000000),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  void _paintTreasureChest(
    Canvas canvas,
    Size size,
    Offset c,
    double breath,
    double proximity,
  ) {
    final chestW = math.min(size.width * 0.185, horizonHeight * 0.40);
    final chestH = chestW * 0.84;

    final left = c.dx - chestW * 0.5;
    final right = c.dx + chestW * 0.5;
    final top = c.dy - chestH * 0.52;
    final seamY = c.dy - chestH * 0.08;
    final bottom = c.dy + chestH * 0.50;

    canvas.drawCircle(
      c,
      chestW * (0.95 + 0.08 * breath),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          c,
          chestW * (0.95 + 0.08 * breath),
          [
            Color.fromARGB(
              ((115 + 35 * breath) * (0.85 + 0.15 * proximity)).round(),
              255,
              212,
              128,
            ),
            Color.fromARGB((95 + 28 * breath).round(), 184, 68, 255),
            const Color(0x00000000),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    final handleRect = Rect.fromCenter(
      center: Offset(c.dx, top - chestH * 0.02),
      width: chestW * 0.28,
      height: chestH * 0.16,
    );
    canvas.drawArc(
      handleRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.3, chestW * 0.038)
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          handleRect.topLeft,
          handleRect.bottomRight,
          const [Color(0xFFFFF5B8), Color(0xFFE09224)],
        ),
    );

    final lidPath = Path()
      ..moveTo(left - chestW * 0.02, seamY)
      ..lineTo(left, top + chestH * 0.18)
      ..quadraticBezierTo(c.dx, top - chestH * 0.10, right, top + chestH * 0.18)
      ..lineTo(right + chestW * 0.02, seamY)
      ..close();

    canvas.drawPath(
      lidPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(c.dx, top),
          Offset(c.dx, seamY),
          const [
            Color(0xFFA048FF),
            Color(0xFF6B18C8),
            Color(0xFF420A85),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    final bodyPath = Path()
      ..moveTo(left, seamY)
      ..lineTo(right, seamY)
      ..lineTo(right - chestW * 0.06, bottom)
      ..lineTo(left + chestW * 0.06, bottom)
      ..close();

    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(left, seamY),
          Offset(right, bottom),
          const [
            Color(0xFF56109E),
            Color(0xFF7D24DB),
            Color(0xFF3E087A),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    final goldShader = ui.Gradient.linear(
      Offset(left, top),
      Offset(right, bottom),
      const [
        Color(0xFFFFF2A6),
        Color(0xFFFFCA4F),
        Color(0xFFC47314),
        Color(0xFFFFE588),
      ],
      const [0.0, 0.35, 0.70, 1.0],
    );
    final goldStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.2, chestW * 0.038)
      ..strokeJoin = StrokeJoin.round
      ..shader = goldShader;

    canvas.drawPath(lidPath, goldStroke);
    canvas.drawPath(bodyPath, goldStroke);

    for (final sx in [left + chestW * 0.18, right - chestW * 0.18]) {
      final strapTopY = top + chestH * 0.09;
      final strapBottomX =
          sx < c.dx ? sx + chestW * 0.02 : sx - chestW * 0.02;
      canvas.drawLine(
        Offset(sx, strapTopY),
        Offset(strapBottomX, bottom),
        Paint()
          ..strokeWidth = math.max(2.6, chestW * 0.045)
          ..strokeCap = StrokeCap.round
          ..shader = goldShader,
      );
    }

    canvas.drawLine(
      Offset(left - chestW * 0.02, seamY),
      Offset(right + chestW * 0.02, seamY),
      Paint()
        ..strokeWidth = math.max(3.0, chestW * 0.055)
        ..strokeCap = StrokeCap.round
        ..shader = goldShader,
    );

    final lockCenter = Offset(c.dx, seamY + chestH * 0.11);
    final lockR = chestW * 0.14;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: lockCenter,
          width: lockR * 1.9,
          height: lockR * 2.1,
        ),
        Radius.circular(lockR * 0.45),
      ),
      Paint()..shader = goldShader,
    );

    final starRadius = chestW * (0.21 + 0.025 * breath);
    canvas.drawCircle(
      lockCenter,
      starRadius * 1.45,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          lockCenter,
          starRadius * 1.45,
          [
            Color.fromARGB((225 + 30 * breath).round(), 255, 252, 215),
            const Color(0xB8FFBE3B),
            const Color(0x00FF8C00),
          ],
          const [0.0, 0.36, 1.0],
        ),
    );

    final cw = starRadius * 0.22;
    final emblemPath = Path()
      ..moveTo(lockCenter.dx, lockCenter.dy - starRadius)
      ..quadraticBezierTo(
        lockCenter.dx + cw,
        lockCenter.dy - cw,
        lockCenter.dx + starRadius,
        lockCenter.dy,
      )
      ..quadraticBezierTo(
        lockCenter.dx + cw,
        lockCenter.dy + cw,
        lockCenter.dx,
        lockCenter.dy + starRadius,
      )
      ..quadraticBezierTo(
        lockCenter.dx - cw,
        lockCenter.dy + cw,
        lockCenter.dx - starRadius,
        lockCenter.dy,
      )
      ..quadraticBezierTo(
        lockCenter.dx - cw,
        lockCenter.dy - cw,
        lockCenter.dx,
        lockCenter.dy - starRadius,
      )
      ..close();

    canvas.drawPath(
      emblemPath,
      Paint()
        ..shader = ui.Gradient.radial(
          lockCenter,
          starRadius,
          const [
            Color(0xFFFFFFFF),
            Color(0xFFFFE57A),
            Color(0xFFE58C18),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant LevelHorizonPainter oldDelegate) =>
      oldDelegate.horizonHeight != horizonHeight;
}

class _HorizonStar {
  const _HorizonStar({
    required this.nx,
    required this.ny,
    required this.radius,
    required this.baseAlpha,
    required this.phase,
    required this.harmonic,
  });

  final double nx;
  final double ny;
  final double radius;
  final double baseAlpha;
  final double phase;
  final int harmonic;
}
