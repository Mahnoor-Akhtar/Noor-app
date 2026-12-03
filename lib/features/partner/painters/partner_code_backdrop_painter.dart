import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the cosmic Islamic environment for the Partner Code screen matching
/// `partner code.png`: deep purple sky, top/bottom golden scalloped arch with
/// geometric lattice corners, golden crescent moon, left/right hanging
/// lanterns, illuminated mosque with water reflection, and twinkling stars.
class PartnerCodeBackdropPainter extends CustomPainter {
  PartnerCodeBackdropPainter({required Animation<double> ambientAnimation})
      : _ambientAnimation = ambientAnimation,
        _stars = _generateStars(),
        super(repaint: ambientAnimation);

  final Animation<double> _ambientAnimation;
  final List<_PartnerStar> _stars;

  static List<_PartnerStar> _generateStars() {
    final rng = math.Random(61904);
    const palette = [
      Color(0xFFFFFFFF),
      Color(0xFFF6DCFF),
      Color(0xFFFFE5B4),
      Color(0xFFD69EFF),
    ];

    return List<_PartnerStar>.generate(155, (i) {
      return _PartnerStar(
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
    final t = _ambientAnimation.value;
    final twoPiT = t * 2.0 * math.pi;
    final breath = 0.5 + 0.5 * math.sin(twoPiT * 2.0);

    // 1. Deep purple cosmic sky.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(w * 0.45, h * 0.22),
          size.longestSide * 0.82,
          const [
            Color(0xFF340B6D),
            Color(0xFF1D0548),
            Color(0xFF0E0228),
            Color(0xFF070016),
          ],
          const [0.0, 0.30, 0.65, 1.0],
        ),
    );

    // Twinkling stars & 4-point celestial flares.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final s in _stars) {
      final twinkle = 0.60 + 0.40 * math.sin(twoPiT * s.harmonic + s.phase);
      dotPaint.color = s.color.withValues(
        alpha: (s.baseAlpha * twinkle).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(s.nx * w, s.ny * h), s.radius, dotPaint);
    }

    _paintFourPointStar(canvas, Offset(w * 0.275, h * 0.036), w * 0.016, twoPiT);
    _paintFourPointStar(canvas, Offset(w * 0.578, h * 0.145), w * 0.013, twoPiT + 1.5);
    _paintFourPointStar(canvas, Offset(w * 0.828, h * 0.036), w * 0.011, twoPiT + 2.8);
    _paintFourPointStar(canvas, Offset(w * 0.495, h * 0.955), w * 0.014, twoPiT + 0.7);

    // 2. Soft purple clouds on the right horizon behind mosque/moon.
    _paintRightHorizonClouds(canvas, size, twoPiT);

    // 3. Glowing golden textured crescent moon in upper-right.
    _paintGoldenCrescentMoon(canvas, size, breath);

    // 4. Illuminated golden-rimmed mosque & shimmering water reflection.
    _paintIlluminatedMosque(canvas, size, breath);

    // 5. Two warm hanging Ramadan lanterns (upper-left & upper-right).
    _paintLantern(canvas, w: w, h: h, cx: w * 0.080, isLeft: true);
    _paintLantern(canvas, w: w, h: h, cx: w * 0.922, isLeft: false);

    // 6. Top & bottom golden scalloped Islamic borders with geometric lattice.
    _paintTopAndBottomLatticeFrames(canvas, size);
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

  void _paintRightHorizonClouds(Canvas canvas, Size size, double twoPiT) {
    final w = size.width;
    final h = size.height;
    final drift = math.sin(twoPiT) * w * 0.008;

    const puffs = [
      (0.76, 0.215, 0.095),
      (0.84, 0.195, 0.105),
      (0.94, 0.185, 0.115),
      (0.68, 0.228, 0.080),
    ];
    for (final p in puffs) {
      final center = Offset(w * p.$1 - drift, h * p.$2);
      final r = w * p.$3;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.22)
          ..shader = ui.Gradient.radial(
            center - Offset(0, r * 0.3),
            r * 1.15,
            const [
              Color(0x997024C2),
              Color(0xCC3C0B78),
              Color(0x00150236),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }
  }

  void _paintGoldenCrescentMoon(Canvas canvas, Size size, double breath) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.748, h * 0.080);
    final r = math.min(w * 0.092, h * 0.056);

    // Warm golden ambient halo.
    canvas.drawCircle(
      center,
      r * (1.85 + 0.08 * breath),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * (1.85 + 0.08 * breath),
          [
            Color.fromARGB((135 + 25 * breath).round(), 255, 224, 152),
            const Color(0x44E68A3E),
            const Color(0x00000000),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    // Crescent path formed by outer circle minus shifted inner circle.
    final outer = Path()
      ..addOval(Rect.fromCircle(center: center, radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(r * 0.38, -r * 0.30),
          radius: r * 0.86,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);

    canvas.drawPath(
      crescent,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
        ..color = const Color(0x88FFD984),
    );

    canvas.drawPath(
      crescent,
      Paint()
        ..shader = ui.Gradient.radial(
          center + Offset(-r * 0.35, r * 0.25),
          r * 1.4,
          const [
            Color(0xFFFFFCE2),
            Color(0xFFFFDF8E),
            Color(0xFFE89844),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  void _paintIlluminatedMosque(Canvas canvas, Size size, double breath) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.232;
    final centerX = w * 0.342;

    // Horizon violet-gold glow behind the grand mosque.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, horizonY),
        width: w * 0.56,
        height: h * 0.06,
      ),
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14)
        ..shader = ui.Gradient.radial(
          Offset(centerX, horizonY),
          w * 0.28,
          [
            Color.fromARGB((185 + 25 * breath).round(), 255, 206, 158),
            const Color(0x88BA48FF),
            const Color(0x00000000),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    final path = Path()..moveTo(w * 0.11, horizonY);
    path.lineTo(w * 0.13, h * 0.205);
    _addDome(path, cx: w * 0.155, baseY: h * 0.205, width: w * 0.036, height: h * 0.018);
    _addMinaret(path, cx: w * 0.185, baseY: h * 0.205, width: w * 0.022, topY: h * 0.072);
    _addDome(path, cx: w * 0.236, baseY: h * 0.194, width: w * 0.066, height: h * 0.036);
    _addDome(path, cx: centerX, baseY: h * 0.182, width: w * 0.116, height: h * 0.064);
    _addDome(path, cx: w * 0.436, baseY: h * 0.194, width: w * 0.060, height: h * 0.032);
    _addMinaret(path, cx: w * 0.494, baseY: h * 0.205, width: w * 0.022, topY: h * 0.095);
    _addDome(path, cx: w * 0.542, baseY: h * 0.210, width: w * 0.044, height: h * 0.022);
    _addDome(path, cx: w * 0.592, baseY: h * 0.214, width: w * 0.032, height: h * 0.015);
    path.lineTo(w * 0.65, horizonY);
    path.close();

    // Mosque body shaded in rich plum-violet with golden top-edge rim.
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(centerX, h * 0.08),
          Offset(centerX, horizonY),
          const [
            Color(0xFF381266),
            Color(0xFF1F0644),
            Color(0xFF120229),
          ],
          const [0.0, 0.52, 1.0],
        ),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..shader = ui.Gradient.linear(
          Offset(centerX, h * 0.07),
          Offset(centerX, horizonY),
          const [
            Color(0xEEFFE099),
            Color(0xAAE6925A),
            Color(0x448A2BE2),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Warm golden arched portal & flanking arcade windows.
    void drawArchPortal(double nx, double bottomY, double pw, double ph, {bool bright = false}) {
      final cx = w * nx;
      final top = bottomY - ph;
      final hw = pw * 0.5;
      final arch = Path()
        ..moveTo(cx - hw, bottomY)
        ..lineTo(cx - hw, top + ph * 0.45)
        ..quadraticBezierTo(cx - hw * 0.7, top + 1.5, cx, top)
        ..quadraticBezierTo(cx + hw * 0.7, top + 1.5, cx + hw, top + ph * 0.45)
        ..lineTo(cx + hw, bottomY)
        ..close();

      canvas.drawPath(
        arch,
        Paint()
          ..blendMode = BlendMode.plus
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, bright ? 8 : 4)
          ..color = Color.fromARGB(bright ? 190 : 120, 255, 178, 92),
      );
      canvas.drawPath(
        arch,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx, top),
            Offset(cx, bottomY),
            const [
              Color(0xFFFFFAE0),
              Color(0xFFFFC974),
              Color(0xFFE6783A),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }

    drawArchPortal(0.342, horizonY, w * 0.036, h * 0.036, bright: true);
    for (final wx in [0.222, 0.240, 0.258, 0.285, 0.305, 0.378, 0.398, 0.424, 0.440, 0.456]) {
      drawArchPortal(wx, horizonY, w * 0.011, h * 0.018);
    }
    for (final mx in [0.185, 0.494]) {
      drawArchPortal(mx, h * 0.140, w * 0.008, h * 0.012);
      drawArchPortal(mx, h * 0.175, w * 0.008, h * 0.012);
    }

    // Water surface & shimmering golden-purple reflection below the mosque.
    canvas.drawRect(
      Rect.fromLTRB(0, horizonY, w, h * 0.260),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, horizonY),
          Offset(0, h * 0.260),
          const [
            Color(0x883A0E6E),
            Color(0x441B043B),
            Color(0x000A011B),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    final reflectPaint = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
    for (var i = 0; i < 6; i++) {
      final ry = horizonY + 3.0 + i * 4.2;
      final rw = w * (0.28 - i * 0.035);
      reflectPaint.color = Color.fromARGB(
        (135 - i * 18).clamp(0, 255),
        255,
        205,
        155,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(centerX, ry), width: rw, height: 1.8),
          const Radius.circular(1),
        ),
        reflectPaint,
      );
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

  void _paintLantern(
    Canvas canvas, {
    required double w,
    required double h,
    required double cx,
    required bool isLeft,
  }) {
    final bodyW = w * 0.088;
    final domeTopY = h * 0.072;
    final glassTopY = h * 0.100;
    final glassBottomY = h * 0.156;
    final finialBottomY = h * 0.178;
    final topRingY = domeTopY - 5;
    final glowCenter = Offset(cx, (glassTopY + glassBottomY) * 0.5);

    canvas.drawCircle(
      glowCenter,
      w * 0.13,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          glowCenter,
          w * 0.13,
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
      ..strokeWidth = 1.35
      ..color = const Color(0xFFD89F8A);
    for (var y = 0.0; y < topRingY - 3; y += 5.2) {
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
            isLeft ? const Color(0xFF9C5E4E) : const Color(0xFFE8AE7C),
            const Color(0xFFCF8A66),
            isLeft ? const Color(0xFFE8AE7C) : const Color(0xFF8C4E42),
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

  void _paintTopAndBottomLatticeFrames(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Top scalloped golden Islamic arch border.
    final topBorder = Path()
      ..moveTo(0, h * 0.068)
      ..quadraticBezierTo(w * 0.09, h * 0.068, w * 0.15, h * 0.032)
      ..quadraticBezierTo(w * 0.23, h * 0.002, w * 0.34, h * 0.002)
      ..lineTo(w * 0.66, h * 0.002)
      ..quadraticBezierTo(w * 0.77, h * 0.002, w * 0.85, h * 0.032)
      ..quadraticBezierTo(w * 0.91, h * 0.068, w, h * 0.068);

    final topFill = Path.from(topBorder)
      ..lineTo(w, 0)
      ..lineTo(0, 0)
      ..close();

    _drawCornerLatticeRegion(canvas, size, topFill, isTop: true);

    // Bottom mirrored scalloped golden Islamic border.
    final bottomBorder = Path()
      ..moveTo(0, h * 0.905)
      ..quadraticBezierTo(w * 0.12, h * 0.905, w * 0.21, h * 0.955)
      ..quadraticBezierTo(w * 0.28, h * 0.996, w * 0.38, h * 0.998)
      ..lineTo(w * 0.62, h * 0.998)
      ..quadraticBezierTo(w * 0.72, h * 0.996, w * 0.79, h * 0.955)
      ..quadraticBezierTo(w * 0.88, h * 0.905, w, h * 0.905);

    final bottomFill = Path.from(bottomBorder)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    _drawCornerLatticeRegion(canvas, size, bottomFill, isTop: false);

    // Bottom center subtle violet glow.
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.985),
      w * 0.22,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(w * 0.5, h * 0.985),
          w * 0.22,
          const [
            Color(0x99BA4CFF),
            Color(0x446B14BD),
            Color(0x00000000),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // Golden-lilac border strokes for both top and bottom scalloped frames.
    final goldBorderShader = ui.Gradient.linear(
      Offset(0, 0),
      Offset(w, 0),
      const [
        Color(0xAA9E58D4),
        Color(0xEEFFE099),
        Color(0xFFBA68F6),
        Color(0xEEFFE099),
        Color(0xAA9E58D4),
      ],
      const [0.0, 0.22, 0.50, 0.78, 1.0],
    );
    final frameGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
      ..color = const Color(0x55E8A85A);
    final frameLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = goldBorderShader;

    canvas.drawPath(topBorder, frameGlow);
    canvas.drawPath(topBorder, frameLine);
    canvas.drawPath(bottomBorder, frameGlow);
    canvas.drawPath(bottomBorder, frameLine);
  }

  void _drawCornerLatticeRegion(
    Canvas canvas,
    Size size,
    Path clipPath, {
    required bool isTop,
  }) {
    canvas.save();
    canvas.clipPath(clipPath);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xCC120329),
    );

    // Geometric diamond/star lattice lines inside the spandrels.
    final latticePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0x667C46B8);
    final w = size.width;
    final h = size.height;
    final yStart = isTop ? 0.0 : h * 0.89;
    final yEnd = isTop ? h * 0.09 : h;
    const step = 18.0;

    for (var x = -h * 0.12; x < w + h * 0.12; x += step) {
      canvas.drawLine(
        Offset(x, yStart),
        Offset(x + (yEnd - yStart), yEnd),
        latticePaint,
      );
      canvas.drawLine(
        Offset(x + (yEnd - yStart), yStart),
        Offset(x, yEnd),
        latticePaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PartnerCodeBackdropPainter oldDelegate) => false;
}

class _PartnerStar {
  const _PartnerStar({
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
