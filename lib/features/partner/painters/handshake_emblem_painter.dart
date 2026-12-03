import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the sculpted 3D glowing purple-white handshake emblem encircled by a
/// tilted luminous golden orbital ring, matching `partner code.png`.
class HandshakeEmblemPainter extends CustomPainter {
  HandshakeEmblemPainter({required Animation<double> breathAnimation})
      : _breathAnimation = breathAnimation,
        super(repaint: breathAnimation);

  final Animation<double> _breathAnimation;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final s = math.min(size.width, size.height);
    final phase = _breathAnimation.value * 2.0 * math.pi * 2.0;
    final breath = 0.5 + 0.5 * math.sin(phase);

    // 1. Soft lavender-purple cosmic aura behind the handshake.
    canvas.drawCircle(
      c,
      s * 0.48,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          c,
          s * 0.48,
          [
            Color.fromARGB((135 + 30 * breath).round(), 202, 118, 255),
            Color.fromARGB((75 + 20 * breath).round(), 142, 42, 238),
            const Color(0x00000000),
          ],
          const [0.0, 0.48, 1.0],
        ),
    );

    // 2. Back half of the tilted golden orbital ring.
    _paintOrbitalArc(canvas, c, s, startAngle: math.pi, sweep: math.pi, breath: breath);

    // 3. Sculpted 3D glowing handshake hands & cuffs.
    _paintHandshake(canvas, c, s, breath);

    // 4. Front half of the tilted golden orbital ring wrapping around the clasp.
    _paintOrbitalArc(canvas, c, s, startAngle: 0.0, sweep: math.pi, breath: breath);
  }

  void _paintOrbitalArc(
    Canvas canvas,
    Offset c,
    double s, {
    required double startAngle,
    required double sweep,
    required double breath,
  }) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.40);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: s * 0.96,
      height: s * 0.34,
    );

    canvas.drawArc(
      rect,
      startAngle,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.045
        ..strokeCap = StrokeCap.round
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03)
        ..color = Color.fromARGB((150 + 40 * breath).round(), 255, 184, 72),
    );

    canvas.drawArc(
      rect,
      startAngle,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.8, s * 0.018)
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          const [
            Color(0xFFFFFCE0),
            Color(0xFFFFCA68),
            Color(0xFFE68428),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    canvas.restore();
  }

  void _paintHandshake(Canvas canvas, Offset c, double s, double breath) {
    final handFill = Paint()
      ..shader = ui.Gradient.linear(
        c - Offset(s * 0.35, s * 0.25),
        c + Offset(s * 0.35, s * 0.28),
        const [
          Color(0xFFFFFFFF),
          Color(0xFFF3D8FF),
          Color(0xFFC486F8),
          Color(0xFF883ED8),
        ],
        const [0.0, 0.32, 0.68, 1.0],
      );

    final rimStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, s * 0.012)
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xEE5B1BA8);

    final highlightStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, s * 0.010)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xCCFFFFFF);

    // Left cuff & wrist.
    final leftCuff = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.17, height: s * 0.24),
      Radius.circular(s * 0.032),
    );
    canvas.save();
    canvas.translate(c.dx - s * 0.33, c.dy - s * 0.13);
    canvas.rotate(0.55);
    _drawSculptedRRect(canvas, leftCuff, handFill, rimStroke, highlightStroke);
    canvas.restore();

    // Right cuff & wrist.
    final rightCuff = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.17, height: s * 0.24),
      Radius.circular(s * 0.032),
    );
    canvas.save();
    canvas.translate(c.dx + s * 0.33, c.dy - s * 0.13);
    canvas.rotate(-0.55);
    _drawSculptedRRect(canvas, rightCuff, handFill, rimStroke, highlightStroke);
    canvas.restore();

    // Left palm & forearm connecting into the central clasp.
    final leftHand = Path()
      ..moveTo(c.dx - s * 0.28, c.dy - s * 0.16)
      ..cubicTo(
        c.dx - s * 0.16,
        c.dy - s * 0.24,
        c.dx - s * 0.03,
        c.dy - s * 0.22,
        c.dx + s * 0.07,
        c.dy - s * 0.12,
      )
      ..cubicTo(
        c.dx + s * 0.16,
        c.dy - s * 0.03,
        c.dx + s * 0.14,
        c.dy + s * 0.14,
        c.dx + s * 0.02,
        c.dy + s * 0.20,
      )
      ..cubicTo(
        c.dx - s * 0.10,
        c.dy + s * 0.24,
        c.dx - s * 0.24,
        c.dy + s * 0.12,
        c.dx - s * 0.30,
        c.dy - s * 0.02,
      )
      ..close();
    canvas.drawPath(leftHand, handFill);
    canvas.drawPath(leftHand, rimStroke);

    // Right palm wrapping over the clasp.
    final rightHand = Path()
      ..moveTo(c.dx + s * 0.28, c.dy - s * 0.16)
      ..cubicTo(
        c.dx + s * 0.16,
        c.dy - s * 0.24,
        c.dx + s * 0.02,
        c.dy - s * 0.21,
        c.dx - s * 0.07,
        c.dy - s * 0.10,
      )
      ..cubicTo(
        c.dx - s * 0.15,
        c.dy - s * 0.01,
        c.dx - s * 0.12,
        c.dy + s * 0.15,
        c.dx + s * 0.01,
        c.dy + s * 0.22,
      )
      ..cubicTo(
        c.dx + s * 0.15,
        c.dy + s * 0.24,
        c.dx + s * 0.26,
        c.dy + s * 0.10,
        c.dx + s * 0.30,
        c.dy - s * 0.02,
      )
      ..close();
    canvas.drawPath(rightHand, handFill);
    canvas.drawPath(rightHand, rimStroke);

    // Top interlocking thumb clasp.
    final thumb = Path()
      ..moveTo(c.dx - s * 0.11, c.dy - s * 0.14)
      ..cubicTo(
        c.dx - s * 0.04,
        c.dy - s * 0.24,
        c.dx + s * 0.08,
        c.dy - s * 0.22,
        c.dx + s * 0.11,
        c.dy - s * 0.13,
      )
      ..cubicTo(
        c.dx + s * 0.06,
        c.dy - s * 0.07,
        c.dx - s * 0.05,
        c.dy - s * 0.07,
        c.dx - s * 0.11,
        c.dy - s * 0.14,
      )
      ..close();
    canvas.drawPath(thumb, handFill);
    canvas.drawPath(thumb, rimStroke);

    // 4 sculpted wrapped fingers underneath the right palm.
    for (var i = 0; i < 4; i++) {
      final fx = c.dx - s * 0.09 + i * s * 0.055;
      final fy = c.dy + s * 0.12 + (i == 1 || i == 2 ? s * 0.03 : 0.0);
      final finger = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(fx, fy),
          width: s * 0.052,
          height: s * 0.095,
        ),
        Radius.circular(s * 0.026),
      );
      canvas.save();
      canvas.translate(fx, fy);
      canvas.rotate(0.45);
      canvas.translate(-fx, -fy);
      canvas.drawRRect(finger, handFill);
      canvas.drawRRect(finger, rimStroke);
      canvas.restore();
    }

    // 3 diagonal clasped knuckle folds across the lower right palm.
    for (var i = 0; i < 3; i++) {
      final fy = c.dy + s * (0.01 + i * 0.052);
      final rx = c.dx + s * (0.14 - i * 0.02);
      final lx = c.dx + s * (0.01 - i * 0.02);
      canvas.drawLine(Offset(lx, fy), Offset(rx, fy + s * 0.035), rimStroke);
    }

    // Specular highlight bloom on the clasped hands.
    canvas.drawCircle(
      c - Offset(0, s * 0.04),
      s * 0.14,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          c - Offset(0, s * 0.04),
          s * 0.14,
          [
            Color.fromARGB((95 + 25 * breath).round(), 255, 255, 255),
            const Color(0x00FFFFFF),
          ],
        ),
    );
  }

  void _drawSculptedRRect(
    Canvas canvas,
    RRect rrect,
    Paint fill,
    Paint stroke,
    Paint highlight,
  ) {
    canvas.drawRRect(rrect, fill);
    canvas.drawRRect(rrect, stroke);
    canvas.drawLine(
      Offset(rrect.left + 4, rrect.top + 4),
      Offset(rrect.right - 4, rrect.top + 4),
      highlight,
    );
  }

  @override
  bool shouldRepaint(covariant HandshakeEmblemPainter oldDelegate) => false;
}

/// Miniature golden mosque divider icon matching `partner code.png`.
class GoldMosqueDividerIconPainter extends CustomPainter {
  const GoldMosqueDividerIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final path = Path()
      ..moveTo(w * 0.08, h * 0.92)
      ..lineTo(w * 0.08, h * 0.60)
      ..lineTo(w * 0.13, h * 0.25)
      ..lineTo(w * 0.18, h * 0.60)
      ..quadraticBezierTo(w * 0.26, h * 0.45, w * 0.34, h * 0.60)
      ..cubicTo(w * 0.36, h * 0.26, w * 0.44, h * 0.16, cx, h * 0.08)
      ..cubicTo(w * 0.56, h * 0.16, w * 0.64, h * 0.26, w * 0.66, h * 0.60)
      ..quadraticBezierTo(w * 0.74, h * 0.45, w * 0.82, h * 0.60)
      ..lineTo(w * 0.87, h * 0.25)
      ..lineTo(w * 0.92, h * 0.60)
      ..lineTo(w * 0.92, h * 0.92)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx, 0),
          Offset(cx, h),
          const [Color(0xFFFFF4B8), Color(0xFFFFC55A), Color(0xFFD98228)],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant GoldMosqueDividerIconPainter oldDelegate) =>
      false;
}

/// Golden hourglass divider icon matching `partner code.png`.
class GoldHourglassPainter extends CustomPainter {
  const GoldHourglassPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final goldShader = ui.Gradient.linear(
      Offset(0, 0),
      Offset(w, h),
      const [Color(0xFFFFF4B8), Color(0xFFFFCA62), Color(0xFFD98228)],
      const [0.0, 0.5, 1.0],
    );

    final barPaint = Paint()
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..shader = goldShader;
    canvas.drawLine(Offset(w * 0.16, h * 0.10), Offset(w * 0.84, h * 0.10), barPaint);
    canvas.drawLine(Offset(w * 0.16, h * 0.90), Offset(w * 0.84, h * 0.90), barPaint);

    final glass = Path()
      ..moveTo(w * 0.24, h * 0.14)
      ..lineTo(w * 0.76, h * 0.14)
      ..cubicTo(w * 0.76, h * 0.40, w * 0.56, h * 0.45, w * 0.54, h * 0.50)
      ..cubicTo(w * 0.56, h * 0.55, w * 0.76, h * 0.60, w * 0.76, h * 0.86)
      ..lineTo(w * 0.24, h * 0.86)
      ..cubicTo(w * 0.24, h * 0.60, w * 0.44, h * 0.55, w * 0.46, h * 0.50)
      ..cubicTo(w * 0.44, h * 0.45, w * 0.24, h * 0.40, w * 0.24, h * 0.14)
      ..close();

    canvas.drawPath(
      glass,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..shader = goldShader,
    );

    // Warm golden sand inside the bottom bulb.
    final sand = Path()
      ..moveTo(w * 0.50, h * 0.65)
      ..lineTo(w * 0.70, h * 0.84)
      ..lineTo(w * 0.30, h * 0.84)
      ..close();
    canvas.drawPath(sand, Paint()..shader = goldShader);
  }

  @override
  bool shouldRepaint(covariant GoldHourglassPainter oldDelegate) => false;
}
