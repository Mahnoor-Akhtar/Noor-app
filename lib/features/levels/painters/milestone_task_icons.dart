import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Glowing night crescent & Surah Mulk scroll icon for Level 6 (Bedtime Azkar).
class BedtimeCrescentBookIcon extends StatelessWidget {
  const BedtimeCrescentBookIcon({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BedtimeIconPainter()),
    );
  }
}

class _BedtimeIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.48, h * 0.44);
    final r = w * 0.30;

    canvas.drawCircle(
      c,
      w * 0.44,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..color = const Color(0x66D4A6FF),
    );

    final outer = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: c + Offset(r * 0.38, -r * 0.22),
          radius: r * 0.80,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(
      crescent,
      Paint()
        ..shader = ui.Gradient.radial(
          c + Offset(-r * 0.2, r * 0.2),
          r * 1.4,
          const [Color(0xFFFFF8DF), Color(0xFFFFCA88), Color(0xFFA1786F)],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Mini stars & closed book below.
    for (final s in const [(0.68, 0.22, 2.0), (0.76, 0.38, 1.5)]) {
      canvas.drawCircle(
        Offset(w * s.$1, h * s.$2),
        s.$3,
        Paint()..color = const Color(0xFFFFF2C8),
      );
    }

    final book = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.52, h * 0.78),
        width: w * 0.56,
        height: h * 0.18,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      book,
      Paint()
        ..shader = ui.Gradient.linear(
          book.outerRect.topLeft,
          book.outerRect.bottomRight,
          const [Color(0xFFD7B6A8), Color(0xFF7D5D52)],
        ),
    );
    canvas.drawRRect(
      book,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFFFE6C8),
    );
  }

  @override
  bool shouldRepaint(covariant _BedtimeIconPainter oldDelegate) => false;
}

/// Glowing golden coin & open palm icon for Level 8 (Daily hidden charity).
class CharityHandCoinIcon extends StatelessWidget {
  const CharityHandCoinIcon({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CharityIconPainter()),
    );
  }
}

class _CharityIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final coinCenter = Offset(w * 0.50, h * 0.34);
    final coinR = w * 0.19;

    canvas.drawCircle(
      coinCenter,
      coinR * 1.9,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..color = const Color(0x77FFD564),
    );

    canvas.drawCircle(
      coinCenter,
      coinR,
      Paint()
        ..shader = ui.Gradient.radial(
          coinCenter - Offset(coinR * 0.25, coinR * 0.25),
          coinR * 1.3,
          const [Color(0xFFFFFCE0), Color(0xFFFFCB48), Color(0xFFC97812)],
          const [0.0, 0.55, 1.0],
        ),
    );
    canvas.drawCircle(
      coinCenter,
      coinR * 0.68,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xAAFFF5C8),
    );

    // Open cradling palm beneath coin.
    final palm = Path()
      ..moveTo(w * 0.14, h * 0.66)
      ..quadraticBezierTo(w * 0.30, h * 0.56, w * 0.48, h * 0.64)
      ..lineTo(w * 0.78, h * 0.62)
      ..quadraticBezierTo(w * 0.88, h * 0.64, w * 0.82, h * 0.72)
      ..quadraticBezierTo(w * 0.62, h * 0.84, w * 0.34, h * 0.82)
      ..lineTo(w * 0.14, h * 0.78)
      ..close();
    canvas.drawPath(
      palm,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.14, h * 0.60),
          Offset(w * 0.84, h * 0.84),
          const [Color(0xFFF6EEFF), Color(0xFFB39DDB)],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _CharityIconPainter oldDelegate) => false;
}

/// Glowing crescent & dawn sun horizon icon for Level 9 (Fasting).
class FastingCrescentSunIcon extends StatelessWidget {
  const FastingCrescentSunIcon({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FastingIconPainter()),
    );
  }
}

class _FastingIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sunC = Offset(w * 0.54, h * 0.56);
    final sunR = w * 0.22;

    canvas.drawCircle(
      sunC,
      sunR * 1.8,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..color = const Color(0x6642A5F5),
    );

    // Dawn sun arc above horizon.
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, w, h * 0.62));
    canvas.drawCircle(
      sunC,
      sunR,
      Paint()
        ..shader = ui.Gradient.radial(
          sunC - Offset(0, sunR * 0.3),
          sunR * 1.3,
          const [Color(0xFFFFF8C8), Color(0xFFFFC248), Color(0xFFE67E1E)],
          const [0.0, 0.55, 1.0],
        ),
    );
    canvas.restore();

    // Horizon bars.
    final barPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8
      ..color = const Color(0xFF90D4FF);
    canvas.drawLine(Offset(w * 0.16, h * 0.64), Offset(w * 0.84, h * 0.64), barPaint);
    canvas.drawLine(
      Offset(w * 0.26, h * 0.74),
      Offset(w * 0.74, h * 0.74),
      barPaint..color = const Color(0xAA64B5F6),
    );

    // Small crescent top-left.
    final mc = Offset(w * 0.30, h * 0.28);
    final mr = w * 0.14;
    final outer = Path()..addOval(Rect.fromCircle(center: mc, radius: mr));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(center: mc + Offset(mr * 0.38, -mr * 0.25), radius: mr * 0.82),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, inner),
      Paint()..color = const Color(0xFFFFF4C8),
    );
  }

  @override
  bool shouldRepaint(covariant _FastingIconPainter oldDelegate) => false;
}

/// Glowing teal-gold mosque arch & lantern icon for Level 10 (6 Rakat Awwabin).
class AwwabinLanternIcon extends StatelessWidget {
  const AwwabinLanternIcon({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AwwabinIconPainter()),
    );
  }
}

class _AwwabinIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.50;

    canvas.drawCircle(
      Offset(cx, h * 0.50),
      w * 0.44,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..color = const Color(0x7726A69A),
    );

    // Pointed arch outline.
    final arch = Path()
      ..moveTo(w * 0.20, h * 0.84)
      ..lineTo(w * 0.20, h * 0.44)
      ..cubicTo(w * 0.20, h * 0.24, w * 0.38, h * 0.16, cx, h * 0.08)
      ..cubicTo(w * 0.62, h * 0.16, w * 0.80, h * 0.24, w * 0.80, h * 0.44)
      ..lineTo(w * 0.80, h * 0.84);
    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          Offset(cx, h * 0.08),
          Offset(cx, h * 0.84),
          const [Color(0xFF9EFFEC), Color(0xFF26A69A)],
        ),
    );

    // Hanging glowing golden lantern centered in the arch.
    canvas.drawLine(
      Offset(cx, h * 0.12),
      Offset(cx, h * 0.34),
      Paint()
        ..strokeWidth = 1.3
        ..color = const Color(0xFFFFD87A),
    );
    final lantern = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, h * 0.48),
        width: w * 0.24,
        height: h * 0.26,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      lantern,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(cx, h * 0.48),
          w * 0.22,
          const [Color(0xFFFFFCE0), Color(0xFFFFC548), Color(0xFFBA6812)],
          const [0.0, 0.55, 1.0],
        ),
    );
    canvas.drawRRect(
      lantern,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFFFEAB5),
    );

    // Bottom horizontal step glow.
    canvas.drawLine(
      Offset(w * 0.14, h * 0.84),
      Offset(w * 0.86, h * 0.84),
      Paint()
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF80CBC4),
    );

    // Subtle sparkle on arch peak.
    const sr = 3.5;
    final star = Path()
      ..moveTo(cx, h * 0.08 - sr)
      ..lineTo(cx + sr * math.cos(math.pi / 4), h * 0.08)
      ..lineTo(cx, h * 0.08 + sr)
      ..lineTo(cx - sr * math.cos(math.pi / 4), h * 0.08)
      ..close();
    canvas.drawPath(star, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _AwwabinIconPainter oldDelegate) => false;
}
