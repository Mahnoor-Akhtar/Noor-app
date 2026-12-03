import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../level2/painters/level2_card_painters.dart';
import '../../progress/painters/prayer_icons_painter.dart';

/// Paints the Task 1 illustration matching `assets/3.png`:
/// a golden-framed teal Islamic pointed arch behind a 3D angled green & gold
/// prayer mat (Janamaz).
class Task1PrayerMatPainter extends StatelessWidget {
  const Task1PrayerMatPainter({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _Task1PrayerMatCustomPainter()),
    );
  }
}

class _Task1PrayerMatCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Background pointed Islamic ogee arch (golden bevel + deep teal inner).
    final archCx = w * 0.56;
    final archW = w * 0.44;
    final archTop = h * 0.06;
    final archBase = h * 0.64;

    final outerArch = Path()
      ..moveTo(archCx - archW * 0.5, archBase)
      ..lineTo(archCx - archW * 0.5, h * 0.32)
      ..cubicTo(
        archCx - archW * 0.48,
        h * 0.19,
        archCx - archW * 0.16,
        archTop + 6,
        archCx,
        archTop,
      )
      ..cubicTo(
        archCx + archW * 0.16,
        archTop + 6,
        archCx + archW * 0.48,
        h * 0.19,
        archCx + archW * 0.5,
        h * 0.32,
      )
      ..lineTo(archCx + archW * 0.5, archBase)
      ..close();

    canvas.drawPath(
      outerArch,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0x66FFD262),
    );
    canvas.drawPath(
      outerArch,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(archCx, archTop),
          Offset(archCx, archBase),
          const [
            Color(0xFFFFEE9C),
            Color(0xFFE8A430),
            Color(0xFF9C5E14),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    final innerArch = Path()
      ..moveTo(archCx - archW * 0.34, archBase - 2)
      ..lineTo(archCx - archW * 0.34, h * 0.34)
      ..cubicTo(
        archCx - archW * 0.32,
        h * 0.24,
        archCx - archW * 0.11,
        archTop + 10,
        archCx,
        archTop + 6,
      )
      ..cubicTo(
        archCx + archW * 0.11,
        archTop + 10,
        archCx + archW * 0.32,
        h * 0.24,
        archCx + archW * 0.34,
        h * 0.34,
      )
      ..lineTo(archCx + archW * 0.34, archBase - 2)
      ..close();

    canvas.drawPath(
      innerArch,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(archCx, archTop + 6),
          Offset(archCx, archBase),
          const [
            Color(0xFF1CB8AA),
            Color(0xFF0A5C6A),
            Color(0xFF062E42),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // 2. 3D angled green & gold prayer mat resting in foreground.
    final matTopLeft = Offset(w * 0.34, h * 0.44);
    final matTopRight = Offset(w * 0.88, h * 0.58);
    final matBotRight = Offset(w * 0.62, h * 0.90);
    final matBotLeft = Offset(w * 0.10, h * 0.74);

    // Soft drop shadow beneath mat.
    final shadowPath = Path()
      ..moveTo(matBotLeft.dx, matBotLeft.dy + 3)
      ..lineTo(matBotRight.dx, matBotRight.dy + 3)
      ..lineTo(matTopRight.dx, matTopRight.dy + 4)
      ..lineTo(matTopLeft.dx, matTopLeft.dy + 4)
      ..close();
    canvas.drawPath(
      shadowPath,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0x88000000),
    );

    // Mat thickness edge.
    final edgePath = Path()
      ..moveTo(matBotLeft.dx, matBotLeft.dy)
      ..lineTo(matBotRight.dx, matBotRight.dy)
      ..lineTo(matBotRight.dx, matBotRight.dy + 3.5)
      ..lineTo(matBotLeft.dx, matBotLeft.dy + 3.5)
      ..close();
    canvas.drawPath(edgePath, Paint()..color = const Color(0xFF064219));

    // Main emerald prayer mat surface.
    final matPath = Path()
      ..moveTo(matTopLeft.dx, matTopLeft.dy)
      ..lineTo(matTopRight.dx, matTopRight.dy)
      ..lineTo(matBotRight.dx, matBotRight.dy)
      ..lineTo(matBotLeft.dx, matBotLeft.dy)
      ..close();

    canvas.drawPath(
      matPath,
      Paint()
        ..shader = ui.Gradient.linear(
          matTopLeft,
          matBotRight,
          const [
            Color(0xFF28CC58),
            Color(0xFF14943A),
            Color(0xFF095E22),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Outer white-gold border & inner geometric panel on the mat.
    canvas.drawPath(
      matPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = const Color(0xFFE6FFF0),
    );

    Offset lerpOffset(Offset a, Offset b, double t) => Offset(
          ui.lerpDouble(a.dx, b.dx, t)!,
          ui.lerpDouble(a.dy, b.dy, t)!,
        );

    final innerTL = lerpOffset(
      lerpOffset(matTopLeft, matTopRight, 0.16),
      lerpOffset(matBotLeft, matBotRight, 0.16),
      0.16,
    );
    final innerTR = lerpOffset(
      lerpOffset(matTopLeft, matTopRight, 0.84),
      lerpOffset(matBotLeft, matBotRight, 0.84),
      0.16,
    );
    final innerBR = lerpOffset(
      lerpOffset(matTopLeft, matTopRight, 0.84),
      lerpOffset(matBotLeft, matBotRight, 0.84),
      0.84,
    );
    final innerBL = lerpOffset(
      lerpOffset(matTopLeft, matTopRight, 0.16),
      lerpOffset(matBotLeft, matBotRight, 0.16),
      0.84,
    );

    final innerPanel = Path()
      ..moveTo(innerTL.dx, innerTL.dy)
      ..lineTo(innerTR.dx, innerTR.dy)
      ..lineTo(innerBR.dx, innerBR.dy)
      ..lineTo(innerBL.dx, innerBL.dy)
      ..close();
    canvas.drawPath(
      innerPanel,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = const Color(0xCCFFE69C),
    );

    // Golden tassels along the bottom edge of the mat.
    final tasselPaint = Paint()
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFDC78);
    for (var i = 0; i < 9; i++) {
      final t = i / 8.0;
      final p = lerpOffset(matBotLeft, matBotRight, t);
      canvas.drawLine(p, p + const Offset(-2.5, 4.0), tasselPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _Task1PrayerMatCustomPainter oldDelegate) =>
      false;
}

/// Paints the Task 2 Tahajjud crescent moon icon with clouds and stars
/// matching `assets/3.png`.
class Task2TahajjudCrescentPainter extends StatelessWidget {
  const Task2TahajjudCrescentPainter({
    super.key,
    required this.ambientAnimation,
    this.size = 64,
  });

  final Animation<double> ambientAnimation;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _Task2TahajjudCrescentCustomPainter(
          ambientAnimation: ambientAnimation,
        ),
      ),
    );
  }
}

class _Task2TahajjudCrescentCustomPainter extends CustomPainter {
  _Task2TahajjudCrescentCustomPainter({
    required Animation<double> ambientAnimation,
  })  : _ambientAnimation = ambientAnimation,
        super(repaint: ambientAnimation);

  final Animation<double> _ambientAnimation;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final twoPiT = _ambientAnimation.value * 2.0 * math.pi;
    final breath = 0.5 + 0.5 * math.sin(twoPiT * 2.0);

    // Mini stars around the crescent.
    final starPaint = Paint()..color = const Color(0xCCFFEAB8);
    for (final s in const [
      (0.18, 0.20, 1.0),
      (0.68, 0.22, 1.1),
      (0.76, 0.44, 0.9),
      (0.56, 0.36, 1.2),
    ]) {
      canvas.drawCircle(Offset(w * s.$1, h * s.$2), s.$3, starPaint);
    }

    paintGoldenFiligreeCrescent(
      canvas,
      moonCenter: Offset(w * 0.48, h * 0.45),
      r: w * 0.33,
      breath: breath,
    );

    // Soft purple clouds beneath the crescent.
    for (final c in const [
      (0.24, 0.80, 0.16),
      (0.48, 0.82, 0.18),
      (0.74, 0.80, 0.16),
    ]) {
      final center = Offset(w * c.$1, h * c.$2);
      final cr = w * c.$3;
      canvas.drawCircle(
        center,
        cr,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, cr * 0.22)
          ..shader = ui.Gradient.radial(
            center + Offset(0, -cr * 0.25),
            cr * 1.15,
            const [
              Color(0xCCA855F7),
              Color(0xCC5B1DA6),
              Color(0x00250B56),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Task2TahajjudCrescentCustomPainter oldDelegate) =>
      false;
}

/// Paints Task 3's glowing Open Quran resting on a wooden Rehal stand with
/// upward golden light rays matching `assets/3.png`.
class Task3QuranRehalPainter extends StatelessWidget {
  const Task3QuranRehalPainter({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _QuranGoldenRaysPainter()),
          const CustomPaint(painter: OpenQuranRehalPainter()),
        ],
      ),
    );
  }
}

class _QuranGoldenRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final origin = Offset(w * 0.5, h * 0.42);

    canvas.drawCircle(
      origin,
      w * 0.48,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
        ..shader = ui.Gradient.radial(
          origin,
          w * 0.48,
          const [
            Color(0xBBFFE99C),
            Color(0x55FFA826),
            Color(0x00000000),
          ],
          const [0.0, 0.50, 1.0],
        ),
    );

    final fan = Path()
      ..moveTo(w * 0.24, h * 0.36)
      ..lineTo(w * 0.14, h * 0.04)
      ..lineTo(w * 0.86, h * 0.04)
      ..lineTo(w * 0.76, h * 0.36)
      ..close();
    canvas.drawPath(
      fan,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..shader = ui.Gradient.linear(
          origin,
          Offset(w * 0.5, 0),
          const [
            Color(0x99FFF2B0),
            Color(0x00FFD062),
          ],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _QuranGoldenRaysPainter oldDelegate) => false;
}

/// Paints the top ornamental gold pointed-arch divider above the Level 3 quote.
class Level3QuoteHeaderDividerPainter extends CustomPainter {
  const Level3QuoteHeaderDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final lineY = h * 0.72;

    canvas.drawLine(
      Offset(0, lineY),
      Offset(cx - 26, lineY),
      Paint()
        ..strokeWidth = 1.2
        ..shader = ui.Gradient.linear(
          Offset(0, lineY),
          Offset(cx - 26, lineY),
          const [Color(0x00FFD27D), Color(0xCCFFE49E)],
        ),
    );
    canvas.drawLine(
      Offset(cx + 26, lineY),
      Offset(w, lineY),
      Paint()
        ..strokeWidth = 1.2
        ..shader = ui.Gradient.linear(
          Offset(cx + 26, lineY),
          Offset(w, lineY),
          const [Color(0xCCFFE49E), Color(0x00FFD27D)],
        ),
    );

    // Center gold pointed ogee arch emblem.
    final arch = Path()
      ..moveTo(cx - 20, lineY)
      ..cubicTo(cx - 20, h * 0.36, cx - 7, h * 0.28, cx, h * 0.08)
      ..cubicTo(cx + 7, h * 0.28, cx + 20, h * 0.36, cx + 20, lineY);
    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFE59E),
    );

    // Flanking small gold 4-point diamond stars.
    void drawMiniStar(Offset pos, double r) {
      final cw = r * 0.26;
      final star = Path()
        ..moveTo(pos.dx, pos.dy - r)
        ..quadraticBezierTo(pos.dx + cw, pos.dy - cw, pos.dx + r, pos.dy)
        ..quadraticBezierTo(pos.dx + cw, pos.dy + cw, pos.dx, pos.dy + r)
        ..quadraticBezierTo(pos.dx - cw, pos.dy + cw, pos.dx - r, pos.dy)
        ..quadraticBezierTo(pos.dx - cw, pos.dy - cw, pos.dx, pos.dy - r)
        ..close();
      canvas.drawPath(star, Paint()..color = const Color(0xFFFFEAA8));
    }

    drawMiniStar(Offset(cx - 32, lineY), 4.2);
    drawMiniStar(Offset(cx + 32, lineY), 4.2);
  }

  @override
  bool shouldRepaint(covariant Level3QuoteHeaderDividerPainter oldDelegate) =>
      false;
}

/// Paints the small symmetric gold arabesque flourish centered below the quote.
class Level3QuoteBottomFlourishPainter extends CustomPainter {
  const Level3QuoteBottomFlourishPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.45;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xDDFFE094);

    // Central diamond/teardrop + symmetric curls.
    final centerDrop = Path()
      ..moveTo(cx, cy - 6)
      ..quadraticBezierTo(cx + 6, cy, cx, cy + 8)
      ..quadraticBezierTo(cx - 6, cy, cx, cy - 6)
      ..close();
    canvas.drawPath(centerDrop, p);

    for (final dir in [-1.0, 1.0]) {
      final wing = Path()
        ..moveTo(cx + dir * 5, cy - 2)
        ..quadraticBezierTo(cx + dir * 16, cy - 8, cx + dir * 24, cy - 1)
        ..quadraticBezierTo(cx + dir * 14, cy + 4, cx + dir * 6, cy + 2);
      canvas.drawPath(wing, p);
    }
  }

  @override
  bool shouldRepaint(covariant Level3QuoteBottomFlourishPainter oldDelegate) =>
      false;
}

/// Paints the glowing wooden & gold Tasbih (prayer beads with golden tassel)
/// for the Darood / Azkar task matching `assets/4.png`.
class TaskDaroodTasbihPainter extends StatelessWidget {
  const TaskDaroodTasbihPainter({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TaskDaroodTasbihCustomPainter()),
    );
  }
}

class _TaskDaroodTasbihCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.48, h * 0.46);

    // Warm golden ambient aura behind the Tasbih.
    canvas.drawCircle(
      center,
      w * 0.46,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
        ..shader = ui.Gradient.radial(
          center,
          w * 0.46,
          const [
            Color(0x99FFD262),
            Color(0x33E68A12),
            Color(0x00000000),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Draw an angled oval loop of 16 glossy brown/amber tasbih beads.
    const beadCount = 16;
    final rx = w * 0.30;
    final ry = h * 0.21;
    final tilt = -0.52;
    final cosT = math.cos(tilt);
    final sinT = math.sin(tilt);

    Offset loopPoint(double angle) {
      final lx = math.cos(angle) * rx;
      final ly = math.sin(angle) * ry;
      return Offset(
        center.dx + lx * cosT - ly * sinT,
        center.dy + lx * sinT + ly * cosT,
      );
    }

    // Connecting cord.
    final cordPath = Path();
    for (var i = 0; i <= 32; i++) {
      final pt = loopPoint((i / 32.0) * math.pi * 2.0);
      if (i == 0) {
        cordPath.moveTo(pt.dx, pt.dy);
      } else {
        cordPath.lineTo(pt.dx, pt.dy);
      }
    }
    cordPath.close();
    canvas.drawPath(
      cordPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFFFD87A),
    );

    final beadRadius = w * 0.068;
    for (var i = 0; i < beadCount; i++) {
      final angle = (i / beadCount) * math.pi * 2.0;
      final p = loopPoint(angle);
      canvas.drawCircle(
        p,
        beadRadius,
        Paint()
          ..shader = ui.Gradient.radial(
            p - Offset(beadRadius * 0.32, beadRadius * 0.35),
            beadRadius * 1.4,
            const [
              Color(0xFFFFE5A8),
              Color(0xFFC2722E),
              Color(0xFF5E2A0E),
            ],
            const [0.0, 0.45, 1.0],
          ),
      );
    }

    // Imam bead + golden tassel extending toward bottom-right.
    final knot = loopPoint(math.pi * 0.34);
    canvas.drawCircle(
      knot,
      beadRadius * 1.2,
      Paint()
        ..shader = ui.Gradient.radial(
          knot - const Offset(1.5, 1.5),
          beadRadius * 1.5,
          const [Color(0xFFFFF4C8), Color(0xFFE69A28), Color(0xFF7A3E0A)],
          const [0.0, 0.5, 1.0],
        ),
    );

    final tasselBase = knot + Offset(w * 0.06, h * 0.05);
    final tasselTipLeft = knot + Offset(w * 0.14, h * 0.24);
    final tasselTipRight = knot + Offset(w * 0.26, h * 0.14);
    final tassel = Path()
      ..moveTo(tasselBase.dx, tasselBase.dy)
      ..lineTo(tasselTipLeft.dx, tasselTipLeft.dy)
      ..quadraticBezierTo(
        (tasselTipLeft.dx + tasselTipRight.dx) * 0.55,
        (tasselTipLeft.dy + tasselTipRight.dy) * 0.55,
        tasselTipRight.dx,
        tasselTipRight.dy,
      )
      ..close();
    canvas.drawPath(
      tassel,
      Paint()
        ..shader = ui.Gradient.linear(
          tasselBase,
          tasselTipLeft,
          const [
            Color(0xFFFFF2A6),
            Color(0xFFE69E24),
            Color(0xFFA65E0E),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _TaskDaroodTasbihCustomPainter oldDelegate) =>
      false;
}

/// Paints the glowing Sujood worshipper on a prayer rug bathed in golden light
/// for Level 5's "12 Sunnat-e-Muakkadah" task matching `assets/5.png`.
class TaskSunnatSujoodPainter extends StatelessWidget {
  const TaskSunnatSujoodPainter({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TaskSunnatSujoodCustomPainter()),
    );
  }
}

class _TaskSunnatSujoodCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final glowOrigin = Offset(w * 0.48, h * 0.24);

    // 1. Radiant warm golden light rays from above.
    canvas.drawCircle(
      glowOrigin,
      w * 0.50,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
        ..shader = ui.Gradient.radial(
          glowOrigin,
          w * 0.50,
          const [
            Color(0xCCFFF2B0),
            Color(0x55FFA826),
            Color(0x00000000),
          ],
          const [0.0, 0.52, 1.0],
        ),
    );

    // 2. Crimson-gold prayer rug base in perspective.
    final rugPath = Path()
      ..moveTo(w * 0.14, h * 0.72)
      ..lineTo(w * 0.90, h * 0.72)
      ..lineTo(w * 0.96, h * 0.86)
      ..lineTo(w * 0.04, h * 0.86)
      ..close();
    canvas.drawPath(
      rugPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, h * 0.72),
          Offset(w * 0.5, h * 0.86),
          const [
            Color(0xFFB85420),
            Color(0xFF7A2812),
          ],
        ),
    );
    canvas.drawPath(
      rugPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFFFD87A),
    );

    // 3. White-robed worshipper in Sujood posture facing right.
    final robeFill = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w * 0.20, h * 0.28),
        Offset(w * 0.72, h * 0.78),
        const [
          Color(0xFFFFFDF8),
          Color(0xFFEBDCD0),
          Color(0xFFBFA698),
        ],
        const [0.0, 0.55, 1.0],
      );

    // Torso / curved back / knees.
    final sujoodBody = Path()
      ..moveTo(w * 0.16, h * 0.74)
      ..lineTo(w * 0.24, h * 0.64)
      ..quadraticBezierTo(w * 0.22, h * 0.34, w * 0.42, h * 0.32)
      ..cubicTo(w * 0.56, h * 0.31, w * 0.65, h * 0.48, w * 0.74, h * 0.64)
      ..lineTo(w * 0.82, h * 0.72)
      ..lineTo(w * 0.64, h * 0.74)
      ..quadraticBezierTo(w * 0.56, h * 0.62, w * 0.44, h * 0.64)
      ..lineTo(w * 0.40, h * 0.74)
      ..close();
    canvas.drawPath(sujoodBody, robeFill);

    // Bowing head + white kufi cap resting toward the rug.
    final headCenter = Offset(w * 0.74, h * 0.66);
    canvas.drawCircle(
      headCenter,
      w * 0.085,
      Paint()..color = const Color(0xFFF6EFEA),
    );
    canvas.drawArc(
      Rect.fromCircle(center: headCenter, radius: w * 0.086),
      -math.pi * 0.85,
      math.pi * 0.8,
      true,
      Paint()..color = const Color(0xFFFFFFFF),
    );

    // Soft golden rim highlight along the top curve of the worshipper.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.24, h * 0.62)
        ..quadraticBezierTo(w * 0.22, h * 0.34, w * 0.42, h * 0.32)
        ..cubicTo(w * 0.56, h * 0.31, w * 0.65, h * 0.48, w * 0.74, h * 0.64),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xAAFFF0A8),
    );
  }

  @override
  bool shouldRepaint(covariant _TaskSunnatSujoodCustomPainter oldDelegate) =>
      false;
}

/// Reusable quote footer with gold pointed-arch header divider and bottom
/// arabesque flourish matching `assets/3.png` and `assets/5.png`.
class LevelQuoteFooter extends StatelessWidget {
  const LevelQuoteFooter({
    super.key,
    required this.quote,
  });

  final String quote;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 22,
            width: double.infinity,
            child: CustomPaint(painter: Level3QuoteHeaderDividerPainter()),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              quote,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(
                fontFamily: 'serif',
                fontStyle: FontStyle.italic,
                color: Color(0xFFF4ECFF),
                fontSize: 14.5,
                letterSpacing: 0.2,
                shadows: [
                  Shadow(
                    color: Color(0x66000000),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          const SizedBox(
            height: 18,
            width: 80,
            child: CustomPaint(painter: Level3QuoteBottomFlourishPainter()),
          ),
        ],
      ),
    );
  }
}
