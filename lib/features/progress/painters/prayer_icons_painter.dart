import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/prayer_progress.dart';

/// Paints the Islamic pointed ogee arch tile container matching `Progress.png`.
class PrayerArchBorderPainter extends CustomPainter {
  const PrayerArchBorderPainter({this.isInteractive = false});

  final bool isInteractive;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = math.min(12.0, w * 0.18);
    final archStartY = h * 0.14;

    final path = Path()
      ..moveTo(0, archStartY)
      ..quadraticBezierTo(w * 0.04, h * 0.05, w * 0.24, h * 0.035)
      ..quadraticBezierTo(w * 0.42, h * 0.025, w * 0.50, 0)
      ..quadraticBezierTo(w * 0.58, h * 0.025, w * 0.76, h * 0.035)
      ..quadraticBezierTo(w * 0.96, h * 0.05, w, archStartY)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, 0),
          Offset(w * 0.5, h),
          const [
            Color(0x66270952),
            Color(0x881A053B),
          ],
        ),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isInteractive ? 1.15 : 1.0
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, 0),
          Offset(w * 0.5, h),
          const [
            Color(0x88F0DBFF),
            Color(0x44BA78FF),
          ],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant PrayerArchBorderPainter oldDelegate) =>
      oldDelegate.isInteractive != isInteractive;
}

/// Paints the crisp white-lavender prayer icon for each of the 5 daily prayers.
class PrayerSymbolPainter extends CustomPainter {
  const PrayerSymbolPainter({required this.prayer});

  final PrayerName prayer;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFF6EEFF);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, size.width * 0.06)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFF6EEFF);

    switch (prayer) {
      case PrayerName.fajr:
        _paintFajrMosque(canvas, size, fill);
      case PrayerName.zuhr:
        _paintZuhrSun(canvas, size, fill);
      case PrayerName.asr:
        _paintAsrCloudSun(canvas, size, fill);
      case PrayerName.maghrib:
        _paintMaghribSunset(canvas, size, fill, stroke);
      case PrayerName.isha:
        _paintIshaMoon(canvas, size, fill);
    }
  }

  void _paintFajrMosque(Canvas canvas, Size size, Paint fill) {
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.88;

    // Mosque dome & body.
    final mosque = Path()
      ..moveTo(w * 0.14, baseY)
      ..lineTo(w * 0.14, h * 0.62)
      ..cubicTo(w * 0.14, h * 0.36, w * 0.32, h * 0.24, w * 0.44, h * 0.18)
      ..cubicTo(w * 0.56, h * 0.24, w * 0.72, h * 0.36, w * 0.72, h * 0.62)
      ..lineTo(w * 0.72, baseY)
      ..close();
    canvas.drawPath(mosque, fill);

    // Top spire.
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w * 0.44, h * 0.13), width: w * 0.06, height: h * 0.12),
      fill,
    );

    // Right minaret tower.
    final minaret = Path()
      ..moveTo(w * 0.77, baseY)
      ..lineTo(w * 0.77, h * 0.42)
      ..lineTo(w * 0.74, h * 0.42)
      ..lineTo(w * 0.82, h * 0.26)
      ..lineTo(w * 0.90, h * 0.42)
      ..lineTo(w * 0.87, h * 0.42)
      ..lineTo(w * 0.87, baseY)
      ..close();
    canvas.drawPath(minaret, fill);
  }

  void _paintZuhrSun(Canvas canvas, Size size, Paint fill) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final r = size.width * 0.23;
    canvas.drawCircle(c, r, fill);

    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4.0;
      final tip = c + Offset(math.cos(a) * size.width * 0.46, math.sin(a) * size.width * 0.46);
      final b1 = c + Offset(math.cos(a - 0.16) * (r + 2.5), math.sin(a - 0.16) * (r + 2.5));
      final b2 = c + Offset(math.cos(a + 0.16) * (r + 2.5), math.sin(a + 0.16) * (r + 2.5));
      canvas.drawPath(
        Path()
          ..moveTo(b1.dx, b1.dy)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(b2.dx, b2.dy)
          ..close(),
        fill,
      );
    }
  }

  void _paintAsrCloudSun(Canvas canvas, Size size, Paint fill) {
    final w = size.width;
    final h = size.height;
    final sunCenter = Offset(w * 0.58, h * 0.38);
    final sunR = w * 0.17;

    canvas.drawCircle(sunCenter, sunR, fill);
    for (var i = 0; i < 6; i++) {
      final a = -math.pi * 0.95 + i * 0.55;
      final p1 = sunCenter + Offset(math.cos(a) * (sunR + 2), math.sin(a) * (sunR + 2));
      final p2 = sunCenter + Offset(math.cos(a) * (sunR + 6), math.sin(a) * (sunR + 6));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..strokeWidth = math.max(1.5, w * 0.055)
          ..strokeCap = StrokeCap.round
          ..color = fill.color,
      );
    }

    // Fluffy cloud silhouette in front.
    final cloud = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(w * 0.14, h * 0.58, w * 0.84, h * 0.84),
          Radius.circular(h * 0.13),
        ),
      )
      ..addOval(Rect.fromCircle(center: Offset(w * 0.36, h * 0.56), radius: w * 0.18))
      ..addOval(Rect.fromCircle(center: Offset(w * 0.58, h * 0.58), radius: w * 0.15));
    canvas.drawPath(cloud, fill);
  }

  void _paintMaghribSunset(Canvas canvas, Size size, Paint fill, Paint stroke) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.68;
    final cx = w * 0.5;
    final sunR = w * 0.22;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, horizonY), radius: sunR),
      math.pi,
      math.pi,
      true,
      fill,
    );

    for (var i = 0; i < 5; i++) {
      final a = -math.pi * 0.85 + i * (math.pi * 0.70 / 4);
      final p1 = Offset(cx, horizonY) +
          Offset(math.cos(a) * (sunR + 3), math.sin(a) * (sunR + 3));
      final p2 = Offset(cx, horizonY) +
          Offset(math.cos(a) * (sunR + 7.5), math.sin(a) * (sunR + 7.5));
      canvas.drawLine(p1, p2, stroke);
    }

    // Double horizon lines beneath setting sun.
    canvas.drawLine(Offset(w * 0.12, horizonY + 3), Offset(w * 0.88, horizonY + 3), stroke);
    canvas.drawLine(Offset(w * 0.24, horizonY + 8), Offset(w * 0.76, horizonY + 8), stroke);
  }

  void _paintIshaMoon(Canvas canvas, Size size, Paint fill) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.48, h * 0.52);
    final r = w * 0.32;

    final outer = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final inner = Path()
      ..addOval(Rect.fromCircle(center: c + Offset(r * 0.38, -r * 0.24), radius: r * 0.78));
    canvas.drawPath(Path.combine(PathOperation.difference, outer, inner), fill);

    // Tiny companion star inside upper-right hollow.
    final sc = Offset(w * 0.68, h * 0.32);
    final sr = w * 0.08;
    final cw = sr * 0.28;
    final star = Path()
      ..moveTo(sc.dx, sc.dy - sr)
      ..quadraticBezierTo(sc.dx + cw, sc.dy - cw, sc.dx + sr, sc.dy)
      ..quadraticBezierTo(sc.dx + cw, sc.dy + cw, sc.dx, sc.dy + sr)
      ..quadraticBezierTo(sc.dx - cw, sc.dy + cw, sc.dx - sr, sc.dy)
      ..quadraticBezierTo(sc.dx - cw, sc.dy - cw, sc.dx, sc.dy - sr)
      ..close();
    canvas.drawPath(star, fill);
  }

  @override
  bool shouldRepaint(covariant PrayerSymbolPainter oldDelegate) =>
      oldDelegate.prayer != prayer;
}

/// Paints the 3D open Quran resting on a wooden Rehal stand matching `Progress.png`.
class OpenQuranRehalPainter extends CustomPainter {
  const OpenQuranRehalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Soft purple-white glow behind the Quran.
    canvas.drawCircle(
      Offset(cx, h * 0.44),
      w * 0.48,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(cx, h * 0.44),
          w * 0.48,
          const [
            Color(0x88CE78FF),
            Color(0x337E22CE),
            Color(0x00000000),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // Wooden Rehal X-stand legs.
    final woodPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w * 0.2, h * 0.45),
        Offset(w * 0.8, h * 0.95),
        const [Color(0xFF9C604E), Color(0xFF5A2A3B), Color(0xFF3E182B)],
        const [0.0, 0.55, 1.0],
      );
    final woodEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xAAE2A87A);

    final legLeft = Path()
      ..moveTo(w * 0.16, h * 0.42)
      ..lineTo(w * 0.26, h * 0.40)
      ..lineTo(w * 0.80, h * 0.92)
      ..lineTo(w * 0.70, h * 0.94)
      ..close();
    final legRight = Path()
      ..moveTo(w * 0.84, h * 0.42)
      ..lineTo(w * 0.74, h * 0.40)
      ..lineTo(w * 0.20, h * 0.92)
      ..lineTo(w * 0.30, h * 0.94)
      ..close();

    canvas.drawPath(legLeft, woodPaint);
    canvas.drawPath(legLeft, woodEdge);
    canvas.drawPath(legRight, woodPaint);
    canvas.drawPath(legRight, woodEdge);

    // Open Quran golden cover backing.
    final coverPath = Path()
      ..moveTo(w * 0.08, h * 0.34)
      ..lineTo(cx, h * 0.56)
      ..lineTo(w * 0.92, h * 0.34)
      ..lineTo(w * 0.86, h * 0.44)
      ..lineTo(cx, h * 0.64)
      ..lineTo(w * 0.14, h * 0.44)
      ..close();
    canvas.drawPath(
      coverPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.1, h * 0.35),
          Offset(w * 0.9, h * 0.64),
          const [Color(0xFFFFD885), Color(0xFFB87028), Color(0xFF6B2D3E)],
          const [0.0, 0.5, 1.0],
        ),
    );

    // Left and right open cream-white pages.
    final leftPage = Path()
      ..moveTo(w * 0.12, h * 0.32)
      ..quadraticBezierTo(w * 0.32, h * 0.26, cx, h * 0.42)
      ..lineTo(cx, h * 0.58)
      ..quadraticBezierTo(w * 0.30, h * 0.42, w * 0.12, h * 0.38)
      ..close();
    final rightPage = Path()
      ..moveTo(w * 0.88, h * 0.32)
      ..quadraticBezierTo(w * 0.68, h * 0.26, cx, h * 0.42)
      ..lineTo(cx, h * 0.58)
      ..quadraticBezierTo(w * 0.70, h * 0.42, w * 0.88, h * 0.38)
      ..close();

    final pageFill = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w * 0.12, h * 0.28),
        Offset(w * 0.88, h * 0.58),
        const [Color(0xFFFFFDF8), Color(0xFFF3E2FF), Color(0xFFDDC0F5)],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawPath(leftPage, pageFill);
    canvas.drawPath(rightPage, pageFill);

    // Center spine crease & subtle script lines.
    canvas.drawLine(
      Offset(cx, h * 0.42),
      Offset(cx, h * 0.58),
      Paint()
        ..strokeWidth = 1.4
        ..color = const Color(0xAA7B42A8),
    );

    final scriptPaint = Paint()
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x6674489E);
    for (var i = 0; i < 4; i++) {
      final t = (i + 1) / 5.0;
      final ly = ui.lerpDouble(h * 0.33, h * 0.40, t)!;
      final cy = ui.lerpDouble(h * 0.43, h * 0.54, t)!;
      canvas.drawLine(Offset(w * 0.20, ly), Offset(w * 0.44, cy), scriptPaint);
      canvas.drawLine(Offset(w * 0.56, cy), Offset(w * 0.80, ly), scriptPaint);
    }
  }

  @override
  bool shouldRepaint(covariant OpenQuranRehalPainter oldDelegate) => false;
}
