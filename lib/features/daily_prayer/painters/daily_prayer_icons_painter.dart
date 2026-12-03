import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../progress/models/prayer_progress.dart';

/// Paints the top-left golden pointed Islamic ogee arch framing cupped dua
/// hands matching `form daily.png`.
class DuaHandsArchPainter extends StatelessWidget {
  const DuaHandsArchPainter({
    super.key,
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.18,
      height: size,
      child: CustomPaint(painter: _DuaHandsArchCustomPainter()),
    );
  }
}

class _DuaHandsArchCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Pointed Islamic ogee arch outline with warm golden-amber glow.
    final arch = Path()
      ..moveTo(w * 0.14, h * 0.88)
      ..lineTo(w * 0.14, h * 0.44)
      ..cubicTo(w * 0.14, h * 0.23, w * 0.34, h * 0.14, w * 0.50, h * 0.04)
      ..cubicTo(w * 0.66, h * 0.14, w * 0.86, h * 0.23, w * 0.86, h * 0.44)
      ..lineTo(w * 0.86, h * 0.88);

    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0x66FFBE6B),
    );
    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, 0),
          Offset(w * 0.5, h * 0.90),
          const [
            Color(0xFFFFF0C2),
            Color(0xFFF3B469),
            Color(0x00A259D8),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // 2. Cupped dua hands inside the arch.
    _paintSingleHand(canvas, w, h, mirror: false);
    _paintSingleHand(canvas, w, h, mirror: true);
  }

  void _paintSingleHand(
    Canvas canvas,
    double w,
    double h, {
    required bool mirror,
  }) {
    canvas.save();
    if (mirror) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    // Palm + wrist fading softly down.
    final palm = Path()
      ..moveTo(w * 0.34, h * 0.90)
      ..lineTo(w * 0.30, h * 0.72)
      ..cubicTo(w * 0.26, h * 0.60, w * 0.26, h * 0.47, w * 0.28, h * 0.38)
      ..quadraticBezierTo(w * 0.31, h * 0.34, w * 0.33, h * 0.39)
      ..lineTo(w * 0.35, h * 0.54)
      ..lineTo(w * 0.37, h * 0.33)
      ..quadraticBezierTo(w * 0.395, h * 0.29, w * 0.415, h * 0.34)
      ..lineTo(w * 0.415, h * 0.52)
      ..lineTo(w * 0.435, h * 0.31)
      ..quadraticBezierTo(w * 0.460, h * 0.28, w * 0.475, h * 0.34)
      ..lineTo(w * 0.470, h * 0.58)
      ..cubicTo(w * 0.495, h * 0.50, w * 0.498, h * 0.42, w * 0.495, h * 0.37)
      ..lineTo(w * 0.492, h * 0.72)
      ..lineTo(w * 0.44, h * 0.90)
      ..close();

    canvas.drawPath(
      palm,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.38, h * 0.30),
          Offset(w * 0.38, h * 0.90),
          const [
            Color(0xFFFDFBFF),
            Color(0xFFDDC8F5),
            Color(0x008A52BE),
          ],
          const [0.0, 0.65, 1.0],
        ),
    );

    // Subtle dark lavender finger separation lines.
    final creasePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, w * 0.015)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x9935115C);
    canvas.drawLine(
      Offset(w * 0.345, h * 0.39),
      Offset(w * 0.355, h * 0.56),
      creasePaint,
    );
    canvas.drawLine(
      Offset(w * 0.412, h * 0.35),
      Offset(w * 0.415, h * 0.55),
      creasePaint,
    );
    canvas.drawLine(
      Offset(w * 0.468, h * 0.35),
      Offset(w * 0.465, h * 0.58),
      creasePaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DuaHandsArchCustomPainter oldDelegate) => false;
}

/// Paints the golden/moon prayer row icons matching `form daily.png`:
/// Fajr sunrise over shimmer water, Zuhr radiant sun, Asr sun near horizon,
/// Maghrib setting dome, and Isha white-lavender crescent with two sparkles.
class DailyPrayerRowIcon extends StatelessWidget {
  const DailyPrayerRowIcon({
    super.key,
    required this.prayer,
    this.size = 32,
  });

  final PrayerName prayer;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _DailyPrayerRowIconPainter(prayer: prayer)),
    );
  }
}

class _DailyPrayerRowIconPainter extends CustomPainter {
  const _DailyPrayerRowIconPainter({required this.prayer});

  final PrayerName prayer;

  @override
  void paint(Canvas canvas, Size size) {
    switch (prayer) {
      case PrayerName.fajr:
        _paintFajrSunrise(canvas, size);
      case PrayerName.zuhr:
        _paintRadiantSun(canvas, size, Offset(size.width * 0.5, size.height * 0.5),
            size.width * 0.24,
            rayCount: 10,
            rayOuter: size.width * 0.44);
      case PrayerName.asr:
        _paintAsrHorizonSun(canvas, size);
      case PrayerName.maghrib:
        _paintMaghribSunset(canvas, size);
      case PrayerName.isha:
        _paintIshaMoon(canvas, size);
    }
  }

  void _paintFajrSunrise(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horY = h * 0.64;

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, w, horY));
    _paintRadiantSun(
      canvas,
      size,
      Offset(w * 0.50, horY + h * 0.02),
      w * 0.21,
      rayCount: 9,
      rayOuter: w * 0.43,
    );
    canvas.restore();

    _drawHorizonLines(canvas, w, horY, h);
  }

  void _paintAsrHorizonSun(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horY = h * 0.72;

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, w, horY));
    _paintRadiantSun(
      canvas,
      size,
      Offset(w * 0.50, h * 0.52),
      w * 0.21,
      rayCount: 10,
      rayOuter: w * 0.43,
    );
    canvas.restore();

    _drawHorizonLines(canvas, w, horY, h);
  }

  void _paintMaghribSunset(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horY = h * 0.68;
    final sunCenter = Offset(w * 0.50, horY);
    final sunR = w * 0.22;

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, w, horY));
    canvas.drawCircle(
      sunCenter,
      sunR * 1.35,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0x66FFAF24),
    );
    canvas.drawCircle(
      sunCenter,
      sunR,
      Paint()
        ..shader = ui.Gradient.radial(
          sunCenter + Offset(0, -sunR * 0.35),
          sunR * 1.4,
          const [
            Color(0xFFFFF4AE),
            Color(0xFFFFBD2B),
            Color(0xFFE87A14),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
    // Tiny top ray crown matching Maghrib icon in form daily.png.
    canvas.drawCircle(
      Offset(w * 0.50, horY - sunR - h * 0.11),
      w * 0.055,
      Paint()..color = const Color(0xFFFFD859),
    );
    canvas.restore();

    _drawHorizonLines(canvas, w, horY, h);
  }

  void _drawHorizonLines(Canvas canvas, double w, double horY, double h) {
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFCD4B);

    linePaint.strokeWidth = 1.6;
    canvas.drawLine(Offset(w * 0.10, horY), Offset(w * 0.90, horY), linePaint);
    linePaint.strokeWidth = 1.3;
    linePaint.color = const Color(0xCCFFAE34);
    canvas.drawLine(
      Offset(w * 0.22, horY + h * 0.11),
      Offset(w * 0.78, horY + h * 0.11),
      linePaint,
    );
    linePaint.color = const Color(0x99E58A28);
    canvas.drawLine(
      Offset(w * 0.34, horY + h * 0.21),
      Offset(w * 0.66, horY + h * 0.21),
      linePaint,
    );
  }

  void _paintRadiantSun(
    Canvas canvas,
    Size size,
    Offset center,
    double radius, {
    required int rayCount,
    required double rayOuter,
  }) {
    final goldFill = Paint()
      ..shader = ui.Gradient.radial(
        center + Offset(-radius * 0.2, -radius * 0.2),
        rayOuter * 1.1,
        const [
          Color(0xFFFFF6B8),
          Color(0xFFFFC836),
          Color(0xFFE68416),
        ],
        const [0.0, 0.58, 1.0],
      );

    canvas.drawCircle(
      center,
      radius * 1.45,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0x55FFB82E),
    );
    canvas.drawCircle(center, radius, goldFill);

    for (var i = 0; i < rayCount; i++) {
      final a = (i * 2 * math.pi / rayCount) - math.pi / 2;
      final tip = center + Offset(math.cos(a) * rayOuter, math.sin(a) * rayOuter);
      final b1 = center +
          Offset(
            math.cos(a - 0.16) * (radius + 2.2),
            math.sin(a - 0.16) * (radius + 2.2),
          );
      final b2 = center +
          Offset(
            math.cos(a + 0.16) * (radius + 2.2),
            math.sin(a + 0.16) * (radius + 2.2),
          );
      canvas.drawPath(
        Path()
          ..moveTo(b1.dx, b1.dy)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(b2.dx, b2.dy)
          ..close(),
        goldFill,
      );
    }
  }

  void _paintIshaMoon(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.44, h * 0.54);
    final r = w * 0.30;

    final outer = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: c + Offset(r * 0.38, -r * 0.32),
          radius: r * 0.84,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);

    canvas.drawPath(
      crescent,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..color = const Color(0x66D8B4FF),
    );
    canvas.drawPath(
      crescent,
      Paint()
        ..shader = ui.Gradient.radial(
          c + Offset(-r * 0.3, r * 0.2),
          r * 1.5,
          const [
            Color(0xFFFFFFFF),
            Color(0xFFEDE2FF),
            Color(0xFFC8A6F5),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    void drawSparkle(Offset pos, double sr) {
      final path = Path()
        ..moveTo(pos.dx, pos.dy - sr)
        ..quadraticBezierTo(pos.dx + sr * 0.12, pos.dy - sr * 0.12, pos.dx + sr, pos.dy)
        ..quadraticBezierTo(pos.dx + sr * 0.12, pos.dy + sr * 0.12, pos.dx, pos.dy + sr)
        ..quadraticBezierTo(pos.dx - sr * 0.12, pos.dy + sr * 0.12, pos.dx - sr, pos.dy)
        ..quadraticBezierTo(pos.dx - sr * 0.12, pos.dy - sr * 0.12, pos.dx, pos.dy - sr)
        ..close();
      canvas.drawPath(path, Paint()..color = const Color(0xFFF6EEFF));
    }

    drawSparkle(Offset(w * 0.72, h * 0.28), w * 0.10);
    drawSparkle(Offset(w * 0.84, h * 0.44), w * 0.065);
  }

  @override
  bool shouldRepaint(covariant _DailyPrayerRowIconPainter oldDelegate) =>
      oldDelegate.prayer != prayer;
}
