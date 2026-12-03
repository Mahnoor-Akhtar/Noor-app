import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Bottom scenery variant for the cosmic sanctuary backdrop.
enum LevelBackdropBottom {
  cloudsAndMosque,
  lakeAndFlowers,
}

/// Paints the cosmic backdrop for Level 2 (`assets/2.png`) and Level 3 (`assets/3.png`):
/// - Deep midnight cosmic indigo/purple sky
/// - Twinkling starfield & 4-point hero flares
/// - Glowing golden filigree crescent moon at top center-left
/// - Ornate hanging golden lanterns on upper left and right
/// - Grand illuminated upper mosque silhouette with foliage
/// - Bottom scenery: either purple clouds + bottom mosque (Level 2) or
///   shimmering reflection lake + purple flowers + clouds (Level 3)
class Level2BackdropPainter extends CustomPainter {
  Level2BackdropPainter({
    required Animation<double> ambientAnimation,
    this.bottomVariant = LevelBackdropBottom.cloudsAndMosque,
  })  : _ambientAnimation = ambientAnimation,
        _stars = _generateStars(),
        super(repaint: ambientAnimation);

  final Animation<double> _ambientAnimation;
  final LevelBackdropBottom bottomVariant;
  final List<_SkyStar> _stars;

  static List<_SkyStar> _generateStars() {
    final rng = math.Random(20262);
    const palette = [
      Color(0xFFFFFFFF),
      Color(0xFFF6DEFF),
      Color(0xFFFFEAB5),
      Color(0xFFCBB2FF),
    ];

    return List<_SkyStar>.generate(155, (i) {
      return _SkyStar(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.35 + rng.nextDouble() * 0.85,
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

    // 1. Deep cosmic night sky gradient.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(w * 0.50, h * 0.18),
          size.longestSide * 0.85,
          const [
            Color(0xFF2B0B68),
            Color(0xFF170442),
            Color(0xFF0A0224),
            Color(0xFF050014),
          ],
          const [0.0, 0.30, 0.66, 1.0],
        ),
    );

    // Subtle upper aurora / nebula wash.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.22),
        width: w * 1.15,
        height: h * 0.24,
      ),
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.09)
        ..shader = ui.Gradient.radial(
          Offset(w * 0.50, h * 0.22),
          w * 0.55,
          const [
            Color(0x367B2CFF),
            Color(0x164912A8),
            Color(0x00000000),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // 2. Twinkling stars across the upper and lower visible sky.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final s in _stars) {
      final twinkle = 0.60 + 0.40 * math.sin(twoPiT * s.harmonic + s.phase);
      dotPaint.color = s.color.withValues(
        alpha: (s.baseAlpha * twinkle).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(s.nx * w, s.ny * h), s.radius, dotPaint);
    }

    _paintFourPointStar(canvas, Offset(w * 0.66, h * 0.045), w * 0.012, twoPiT);
    _paintFourPointStar(canvas, Offset(w * 0.27, h * 0.102), w * 0.010, twoPiT + 1.3);
    _paintFourPointStar(canvas, Offset(w * 0.87, h * 0.130), w * 0.011, twoPiT + 2.4);
    _paintFourPointStar(canvas, Offset(w * 0.43, h * 0.892), w * 0.009, twoPiT + 3.1);
    _paintFourPointStar(canvas, Offset(w * 0.60, h * 0.900), w * 0.009, twoPiT + 4.4);

    // 3. Glowing golden crescent moon in the upper sky.
    _paintGoldenCrescentMoon(
      canvas,
      Offset(w * 0.415, h * 0.062),
      math.min(w * 0.072, h * 0.040),
      breath,
    );

    // 4. Grand illuminated upper mosque silhouette behind the card arch.
    _paintUpperMosque(canvas, size, breath);

    // 5. Hanging ornate golden lanterns on upper left and right edges.
    _paintHangingLantern(
      canvas,
      w: w,
      cx: w * 0.046,
      chainStartY: 0,
      domeTopY: h * 0.112,
      glassTopY: h * 0.138,
      glassBottomY: h * 0.186,
      finialBottomY: h * 0.210,
      breath: breath,
    );
    _paintHangingLantern(
      canvas,
      w: w,
      cx: w * 0.954,
      chainStartY: 0,
      domeTopY: h * 0.112,
      glassTopY: h * 0.138,
      glassBottomY: h * 0.186,
      finialBottomY: h * 0.210,
      breath: breath,
    );

    // 6. Bottom scenery matching the active level reference.
    switch (bottomVariant) {
      case LevelBackdropBottom.cloudsAndMosque:
        _paintBottomSanctuary(canvas, size, twoPiT, breath);
      case LevelBackdropBottom.lakeAndFlowers:
        _paintBottomLakeAndFlowers(canvas, size, twoPiT, breath);
    }
  }

  void _paintFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    double phase,
  ) {
    final pulse = 0.78 + 0.22 * math.sin(phase);
    final r = radius * pulse;
    final cw = r * 0.08;

    canvas.drawCircle(
      center,
      r * 1.4,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * 1.4,
          [
            Color.fromARGB((185 * pulse).round(), 255, 240, 210),
            Color.fromARGB((85 * pulse).round(), 210, 140, 255),
            const Color(0x00000000),
          ],
          const [0.0, 0.40, 1.0],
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

  void _paintGoldenCrescentMoon(
    Canvas canvas,
    Offset center,
    double r,
    double breath,
  ) {
    canvas.drawCircle(
      center,
      r * (2.2 + 0.10 * breath),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * (2.2 + 0.10 * breath),
          [
            Color.fromARGB((140 + 26 * breath).round(), 255, 200, 95),
            const Color(0x55C96820),
            const Color(0x00000000),
          ],
          const [0.0, 0.46, 1.0],
        ),
    );

    final outer = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(r * 0.34, -r * 0.28),
          radius: r * 0.80,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);

    canvas.drawPath(
      crescent,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
        ..color = const Color(0xAAFFCF6E),
    );
    canvas.drawPath(
      crescent,
      Paint()
        ..shader = ui.Gradient.radial(
          center + Offset(-r * 0.28, r * 0.25),
          r * 1.45,
          const [
            Color(0xFFFFFCE0),
            Color(0xFFFFD46B),
            Color(0xFFE69128),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  void _paintUpperMosque(Canvas canvas, Size size, double breath) {
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.268;

    // Warm horizon glow behind the mosque domes.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.22),
        width: w * 0.72,
        height: h * 0.14,
      ),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(w * 0.50, h * 0.22),
          w * 0.38,
          [
            Color.fromARGB((110 + 20 * breath).round(), 255, 178, 108),
            const Color(0x448E38E8),
            const Color(0x00000000),
          ],
          const [0.0, 0.48, 1.0],
        ),
    );

    final path = Path()..moveTo(w * 0.14, baseY);
    path.lineTo(w * 0.16, h * 0.228);
    _addDome(path, cx: w * 0.195, baseY: h * 0.228, width: w * 0.044, height: h * 0.024);
    _addMinaret(path, cx: w * 0.254, baseY: h * 0.226, width: w * 0.022, topY: h * 0.088);
    _addDome(path, cx: w * 0.312, baseY: h * 0.222, width: w * 0.048, height: h * 0.028);
    _addDome(path, cx: w * 0.376, baseY: h * 0.214, width: w * 0.054, height: h * 0.032);
    _addDome(path, cx: w * 0.500, baseY: h * 0.192, width: w * 0.150, height: h * 0.076);
    _addDome(path, cx: w * 0.624, baseY: h * 0.214, width: w * 0.054, height: h * 0.032);
    _addDome(path, cx: w * 0.688, baseY: h * 0.222, width: w * 0.048, height: h * 0.028);
    _addMinaret(path, cx: w * 0.746, baseY: h * 0.226, width: w * 0.022, topY: h * 0.088);
    _addDome(path, cx: w * 0.805, baseY: h * 0.228, width: w * 0.044, height: h * 0.024);
    path.lineTo(w * 0.86, baseY);
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.50, h * 0.09),
          Offset(w * 0.50, baseY),
          const [
            Color(0xFF422266),
            Color(0xFF281048),
            Color(0xFF16072E),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Subtle warm golden rim along the mosque silhouette.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = ui.Gradient.radial(
          Offset(w * 0.50, h * 0.14),
          w * 0.36,
          const [
            Color(0xCCFFD98E),
            Color(0x55E294FF),
            Color(0x00000000),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Warm illuminated arched windows along the mosque facade & minarets.
    final haloPaint = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5)
      ..color = const Color(0x99FFA43B);

    void drawWindow(double nx, double ny, double winW, double winH) {
      final cx = w * nx;
      final bottom = h * ny;
      final top = bottom - winH;
      final hw = winW * 0.5;

      final win = Path()
        ..moveTo(cx - hw, bottom)
        ..lineTo(cx - hw, top + winH * 0.42)
        ..quadraticBezierTo(cx - hw * 0.7, top + 1, cx, top)
        ..quadraticBezierTo(cx + hw * 0.7, top + 1, cx + hw, top + winH * 0.42)
        ..lineTo(cx + hw, bottom)
        ..close();

      canvas.drawPath(win, haloPaint);
      canvas.drawPath(
        win,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx, top),
            Offset(cx, bottom),
            const [
              Color(0xFFFFFAD2),
              Color(0xFFFFC566),
              Color(0xFFE86F2E),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }

    const windows = [
      (0.205, 0.248, 0.011, 0.016),
      (0.228, 0.248, 0.011, 0.016),
      (0.285, 0.246, 0.012, 0.018),
      (0.312, 0.246, 0.012, 0.018),
      (0.340, 0.246, 0.012, 0.018),
      (0.660, 0.246, 0.012, 0.018),
      (0.688, 0.246, 0.012, 0.018),
      (0.715, 0.246, 0.012, 0.018),
      (0.772, 0.248, 0.011, 0.016),
      (0.795, 0.248, 0.011, 0.016),
      // Minaret gallery lights
      (0.254, 0.146, 0.014, 0.014),
      (0.254, 0.184, 0.014, 0.014),
      (0.746, 0.146, 0.014, 0.014),
      (0.746, 0.184, 0.014, 0.014),
    ];
    for (final win in windows) {
      drawWindow(win.$1, win.$2, w * win.$3, h * win.$4);
    }

    // Dark foliage silhouette clusters flanking the mosque horizon.
    final treePaint = Paint()..color = const Color(0xFF0A021D);
    for (final tree in const [
      (0.06, 0.255, 0.06),
      (0.11, 0.248, 0.05),
      (0.89, 0.248, 0.05),
      (0.94, 0.255, 0.06),
    ]) {
      canvas.drawCircle(Offset(w * tree.$1, h * tree.$2), w * tree.$3, treePaint);
    }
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
    required double breath,
  }) {
    final bodyW = w * 0.078;
    final topRingY = domeTopY - 4;
    final glowCenter = Offset(cx, (glassTopY + glassBottomY) * 0.5);

    canvas.drawCircle(
      glowCenter,
      w * (0.12 + 0.01 * breath),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          glowCenter,
          w * (0.12 + 0.01 * breath),
          const [
            Color(0xAAFFC778),
            Color(0x44E87838),
            Color(0x00400860),
          ],
          const [0.0, 0.42, 1.0],
        ),
    );

    final chainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..color = const Color(0xFFE0A46C);
    for (var y = chainStartY; y < topRingY - 3; y += 5.0) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, y + 2.4), width: 2.5, height: 4.2),
        chainPaint,
      );
    }
    canvas.drawCircle(
      Offset(cx, topRingY),
      2.8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35
        ..color = const Color(0xFFF6C68C),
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
          const [
            Color(0xFF9C5440),
            Color(0xFFE49F62),
            Color(0xFF7D3A2E),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    final glassPath = Path()
      ..moveTo(cx - bodyW * 0.48, glassTopY + 2)
      ..lineTo(cx + bodyW * 0.48, glassTopY + 2)
      ..lineTo(cx + bodyW * 0.40, glassBottomY)
      ..lineTo(cx - bodyW * 0.40, glassBottomY)
      ..close();

    canvas.drawPath(
      glassPath,
      Paint()
        ..shader = ui.Gradient.radial(
          glowCenter,
          bodyW * 0.65,
          const [
            Color(0xFFFFFEF2),
            Color(0xFFFFDE82),
            Color(0xFFF3983A),
            Color(0xFFA64A2C),
          ],
          const [0.0, 0.34, 0.70, 1.0],
        ),
    );

    final framePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..color = const Color(0xFF6B2C20);
    canvas.drawPath(glassPath, framePaint);

    for (final frac in [-0.18, 0.18]) {
      final mx = cx + bodyW * frac;
      canvas.drawLine(
        Offset(mx, glassTopY + 2),
        Offset(mx * 0.996 + cx * 0.004, glassBottomY),
        framePaint,
      );
    }

    final basePath = Path()
      ..moveTo(cx - bodyW * 0.42, glassBottomY)
      ..lineTo(cx + bodyW * 0.42, glassBottomY)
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
            Color(0xFF7D3A2E),
            Color(0xFFE09F62),
            Color(0xFF5D261E),
          ],
          const [0.0, 0.48, 1.0],
        ),
    );
  }

  void _paintBottomSanctuary(
    Canvas canvas,
    Size size,
    double twoPiT,
    double breath,
  ) {
    final w = size.width;
    final h = size.height;
    final drift = math.sin(twoPiT) * w * 0.008;

    // Back purple billowing clouds along left and right bottom edges.
    for (final puff in const [
      (0.05, 0.90, 0.14),
      (0.16, 0.89, 0.12),
      (0.26, 0.91, 0.11),
      (0.74, 0.91, 0.11),
      (0.84, 0.89, 0.12),
      (0.95, 0.90, 0.14),
    ]) {
      _paintCloudPuff(
        canvas,
        Offset(w * puff.$1 + drift, h * puff.$2),
        w * puff.$3,
      );
    }

    // Secondary distant mosque silhouette centered at the bottom.
    final baseY = h * 0.995;
    final bottomMosque = Path()..moveTo(w * 0.22, baseY);
    bottomMosque.lineTo(w * 0.24, h * 0.965);
    _addMinaret(bottomMosque, cx: w * 0.285, baseY: h * 0.965, width: w * 0.014, topY: h * 0.905);
    _addDome(bottomMosque, cx: w * 0.355, baseY: h * 0.958, width: w * 0.044, height: h * 0.020);
    _addDome(bottomMosque, cx: w * 0.415, baseY: h * 0.952, width: w * 0.044, height: h * 0.022);
    _addDome(bottomMosque, cx: w * 0.500, baseY: h * 0.944, width: w * 0.095, height: h * 0.040);
    _addDome(bottomMosque, cx: w * 0.585, baseY: h * 0.952, width: w * 0.044, height: h * 0.022);
    _addDome(bottomMosque, cx: w * 0.645, baseY: h * 0.958, width: w * 0.044, height: h * 0.020);
    _addMinaret(bottomMosque, cx: w * 0.715, baseY: h * 0.965, width: w * 0.014, topY: h * 0.905);
    bottomMosque.lineTo(w * 0.78, baseY);
    bottomMosque.close();

    canvas.drawPath(
      bottomMosque,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.50, h * 0.90),
          Offset(w * 0.50, baseY),
          const [
            Color(0xFF3E1C6A),
            Color(0xFF210B42),
            Color(0xFF100326),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Warm golden arched central doorway + flanking windows on bottom mosque.
    final doorGlow = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
      ..color = Color.fromARGB((130 + 30 * breath).round(), 255, 180, 75);
    final doorRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.980),
        width: w * 0.036,
        height: h * 0.032,
      ),
      topLeft: Radius.circular(w * 0.018),
      topRight: Radius.circular(w * 0.018),
    );
    canvas.drawRRect(doorRect, doorGlow);
    canvas.drawRRect(
      doorRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.50, h * 0.964),
          Offset(w * 0.50, h * 0.996),
          const [Color(0xFFFFFCE0), Color(0xFFFFC154)],
        ),
    );

    for (final wx in const [0.355, 0.415, 0.585, 0.645]) {
      final wr = RRect.fromRectAndCorners(
        Rect.fromCenter(
          center: Offset(w * wx, h * 0.978),
          width: w * 0.014,
          height: h * 0.018,
        ),
        topLeft: Radius.circular(w * 0.007),
        topRight: Radius.circular(w * 0.007),
      );
      canvas.drawRRect(wr, doorGlow);
      canvas.drawRRect(wr, Paint()..color = const Color(0xFFFFCE6A));
    }

    // Corner dark foliage sprigs matching bottom corners of 2.png.
    final leafPaint = Paint()..color = const Color(0xF0080116);
    void drawLeafSprig(
      Offset base,
      List<(double angle, double len, double width)> specs,
    ) {
      for (final s in specs) {
        canvas.save();
        canvas.translate(base.dx, base.dy);
        canvas.rotate(s.$1);
        final leaf = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-w * s.$3, -w * s.$2 * 0.45, 0, -w * s.$2)
          ..quadraticBezierTo(w * s.$3, -w * s.$2 * 0.45, 0, 0)
          ..close();
        canvas.drawPath(leaf, leafPaint);
        canvas.restore();
      }
    }

    drawLeafSprig(Offset(-w * 0.01, h + 4), const [
      (0.24, 0.24, 0.024),
      (0.48, 0.28, 0.026),
      (0.76, 0.22, 0.022),
    ]);
    drawLeafSprig(Offset(w * 1.01, h + 4), const [
      (-0.24, 0.24, 0.024),
      (-0.48, 0.28, 0.026),
      (-0.76, 0.22, 0.022),
    ]);
  }

  void _paintBottomLakeAndFlowers(
    Canvas canvas,
    Size size,
    double twoPiT,
    double breath,
  ) {
    final w = size.width;
    final h = size.height;
    final drift = math.sin(twoPiT) * w * 0.008;

    // 1. Purple billowing clouds along left/right lower edges.
    for (final puff in const [
      (0.06, 0.89, 0.14),
      (0.18, 0.90, 0.12),
      (0.82, 0.90, 0.12),
      (0.94, 0.89, 0.14),
    ]) {
      _paintCloudPuff(
        canvas,
        Offset(w * puff.$1 + drift, h * puff.$2),
        w * puff.$3,
      );
    }

    // 2. Shimmering cosmic water reflection at the bottom center.
    final waterTop = h * 0.915;
    canvas.drawRect(
      Rect.fromLTRB(0, waterTop, w, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, waterTop),
          Offset(w * 0.5, h),
          const [
            Color(0xFF1A073E),
            Color(0xFF3E187C),
            Color(0xFF280D58),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.965),
        width: w * 0.54,
        height: h * 0.075,
      ),
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14)
        ..shader = ui.Gradient.radial(
          Offset(w * 0.50, h * 0.965),
          w * 0.28,
          [
            Color.fromARGB((120 + 25 * breath).round(), 220, 155, 255),
            const Color(0x448E38E8),
            const Color(0x00000000),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Subtle horizontal water ripple lines.
    final ripplePaint = Paint()
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x55E2B8FF);
    for (var i = 0; i < 6; i++) {
      final ry = h * (0.935 + i * 0.011);
      final halfSpan = w * (0.14 - i * 0.012);
      canvas.drawLine(
        Offset(w * 0.50 - halfSpan, ry),
        Offset(w * 0.50 + halfSpan, ry),
        ripplePaint,
      );
    }

    // 3. Dark lakeside bushes & foliage clusters on left and right.
    final bushPaint = Paint()..color = const Color(0xFF0B021E);
    for (final b in const [
      (0.05, 0.96, 0.11),
      (0.16, 0.97, 0.09),
      (0.27, 0.98, 0.07),
      (0.73, 0.98, 0.07),
      (0.84, 0.97, 0.09),
      (0.95, 0.96, 0.11),
    ]) {
      canvas.drawCircle(Offset(w * b.$1, h * b.$2), w * b.$3, bushPaint);
    }

    // 4. Blooming violet-purple flowers in bottom-left and bottom-right corners.
    void drawFlower(Offset center, double r) {
      for (var i = 0; i < 6; i++) {
        final angle = i * math.pi / 3;
        final petalCenter =
            center + Offset(math.cos(angle) * r * 0.55, math.sin(angle) * r * 0.55);
        canvas.drawCircle(
          petalCenter,
          r * 0.44,
          Paint()
            ..shader = ui.Gradient.radial(
              center,
              r,
              const [
                Color(0xFFE098FF),
                Color(0xFF8C2CE0),
              ],
            ),
        );
      }
      canvas.drawCircle(center, r * 0.28, Paint()..color = const Color(0xFFFFD866));
    }

    for (final f in const [
      (0.07, 0.945, 0.026),
      (0.14, 0.965, 0.022),
      (0.04, 0.980, 0.020),
      (0.93, 0.945, 0.026),
      (0.86, 0.965, 0.022),
      (0.96, 0.980, 0.020),
    ]) {
      drawFlower(Offset(w * f.$1, h * f.$2), w * f.$3);
    }
  }

  void _paintCloudPuff(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.18)
        ..shader = ui.Gradient.radial(
          center + Offset(0, -radius * 0.28),
          radius * 1.15,
          const [
            Color(0xCC9134EB),
            Color(0xDE4D128F),
            Color(0xF21B043D),
          ],
          const [0.0, 0.52, 1.0],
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
        cx - hw * 1.06,
        baseY - height * 0.45,
        cx - hw * 0.50,
        baseY - height * 0.82,
        cx,
        tipY,
      )
      ..lineTo(cx, tipY - height * 0.20)
      ..lineTo(cx, tipY)
      ..cubicTo(
        cx + hw * 0.50,
        baseY - height * 0.82,
        cx + hw * 1.06,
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
    final capBase = ui.lerpDouble(baseY, topY, 0.85)!;

    path
      ..lineTo(cx - hw, baseY)
      ..lineTo(cx - hw * 0.90, balcony1)
      ..lineTo(cx - hw * 1.32, balcony1)
      ..lineTo(cx - hw * 1.32, balcony1 - 2.0)
      ..lineTo(cx - hw * 0.84, balcony1 - 2.0)
      ..lineTo(cx - hw * 0.76, balcony2)
      ..lineTo(cx - hw * 1.18, balcony2)
      ..lineTo(cx - hw * 1.18, balcony2 - 1.8)
      ..lineTo(cx - hw * 0.70, balcony2 - 1.8)
      ..lineTo(cx - hw * 0.66, capBase)
      ..quadraticBezierTo(cx - hw * 0.72, capBase - 3.5, cx, topY)
      ..lineTo(cx, topY - 4.5)
      ..lineTo(cx, topY)
      ..quadraticBezierTo(cx + hw * 0.72, capBase - 3.5, cx + hw * 0.66, capBase)
      ..lineTo(cx + hw * 0.70, balcony2 - 1.8)
      ..lineTo(cx + hw * 1.18, balcony2 - 1.8)
      ..lineTo(cx + hw * 1.18, balcony2)
      ..lineTo(cx + hw * 0.76, balcony2)
      ..lineTo(cx + hw * 0.84, balcony1 - 2.0)
      ..lineTo(cx + hw * 1.32, balcony1 - 2.0)
      ..lineTo(cx + hw * 1.32, balcony1)
      ..lineTo(cx + hw * 0.90, balcony1)
      ..lineTo(cx + hw, baseY);
  }

  @override
  bool shouldRepaint(covariant Level2BackdropPainter oldDelegate) =>
      oldDelegate.bottomVariant != bottomVariant;
}

class _SkyStar {
  const _SkyStar({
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
