import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the glowing circular Noor orb and static (non-rotating) two
/// interlocking crystal crescent moons positioned above the mosque.
class NoorOrbLogoPainter extends CustomPainter {
  NoorOrbLogoPainter({required Animation<double> ambientAnimation})
      : _ambientAnimation = ambientAnimation,
        super(repaint: ambientAnimation);

  final Animation<double> _ambientAnimation;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final phase = _ambientAnimation.value * 2.0 * math.pi;
    final breath = 0.5 + 0.5 * math.sin(phase);

    final center = Offset(w * 0.5, h * 0.162);
    final r = math.min(w * 0.154, h * 0.094) * (1.0 + 0.012 * breath);

    // 1. Outer violet cosmic halo & top star flare.
    canvas.drawCircle(
      center,
      r * (1.72 + 0.06 * breath),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          r * (1.72 + 0.06 * breath),
          [
            Color.fromARGB((165 + 24 * breath).round(), 164, 42, 248),
            Color.fromARGB((105 + 18 * breath).round(), 120, 14, 206),
            const Color(0x00180238),
          ],
          const [0.45, 0.66, 1.0],
        ),
    );

    // 2. Deep translucent violet glass orb interior.
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          r,
          [
            const Color(0xD8210548),
            const Color(0xCC3C1275),
            Color.fromARGB((185 + 18 * breath).round(), 106, 48, 168),
            Color.fromARGB((225 + 18 * breath).round(), 178, 102, 238),
          ],
          const [0.0, 0.56, 0.87, 1.0],
        ),
    );

    // 3. Crisp glowing glass rim & top/bottom rim hotspots.
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(3.5, r * 0.045)
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.036)
        ..color = Color.fromARGB((180 + 30 * breath).round(), 206, 94, 255),
    );

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, r * 0.014)
        ..shader = ui.Gradient.sweep(
          center,
          const [
            Color(0xE8D46EFF),
            Color(0xFFFBEBFF),
            Color(0xE8A944F5),
            Color(0xFFFFFFFF),
            Color(0xE8B452F8),
            Color(0xFFFCEEFF),
            Color(0xE8D46EFF),
          ],
          const [0.0, 0.22, 0.42, 0.50, 0.68, 0.78, 1.0],
        ),
    );

    for (final angle in [-math.pi / 2, math.pi / 2]) {
      final pos = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      canvas.drawCircle(
        pos,
        r * 0.14,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(
            pos,
            r * 0.14,
            const [
              Color(0xEEFFFFFF),
              Color(0xAAEC92FF),
              Color(0x00B23EE7),
            ],
            const [0.0, 0.35, 1.0],
          ),
      );
    }

    // 4. Static non-rotating two interlocking crystal crescent moons.
    canvas.save();
    canvas.translate(center.dx, center.dy);

    _paintCrescent(
      canvas: canvas,
      body: _buildLeftCrescent(r),
      facet: _buildLeftInnerFacet(r),
      ridge: _buildLeftRidgeLine(r),
      r: r,
      start: Offset(-r * 0.72, -r * 0.36),
      end: Offset(r * 0.22, r * 0.30),
      specular: Offset(-r * 0.45, r * 0.16),
      breath: breath,
    );

    _paintCrescent(
      canvas: canvas,
      body: _buildRightCrescent(r),
      facet: _buildRightInnerFacet(r),
      ridge: _buildRightRidgeLine(r),
      r: r,
      start: Offset(r * 0.72, r * 0.34),
      end: Offset(-r * 0.14, -r * 0.36),
      specular: Offset(r * 0.46, -r * 0.10),
      breath: breath,
    );

    canvas.restore();
  }

  void _paintCrescent({
    required Canvas canvas,
    required Path body,
    required Path facet,
    required Path ridge,
    required double r,
    required Offset start,
    required Offset end,
    required Offset specular,
    required double breath,
  }) {
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.08
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.055)
        ..color = Color.fromARGB((95 + 25 * breath).round(), 184, 82, 255),
    );

    canvas.drawPath(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          start,
          end,
          const [
            Color(0xE26A33A6),
            Color(0xEA9860CD),
            Color(0xF5E4C2F8),
            Color(0xFAFFFFFF),
          ],
          const [0.0, 0.40, 0.76, 1.0],
        ),
    );

    canvas.save();
    canvas.clipPath(body);

    canvas.drawPath(
      facet,
      Paint()
        ..shader = ui.Gradient.linear(
          end,
          start,
          const [
            Color(0xF8FFFFFF),
            Color(0xE0EAC6FA),
            Color(0x5C9858D2),
            Color(0x106020A0),
          ],
          const [0.0, 0.34, 0.70, 1.0],
        ),
    );

    canvas.drawCircle(
      specular,
      r * 0.28,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          specular,
          r * 0.28,
          [
            Color.fromARGB((185 + 25 * breath).round(), 255, 250, 255),
            const Color(0x66EEC2FF),
            const Color(0x00B866FF),
          ],
          const [0.0, 0.42, 1.0],
        ),
    );

    canvas.drawPath(
      ridge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, r * 0.008)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xDDFBEBFF),
    );

    canvas.restore();

    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.1, r * 0.010)
        ..strokeJoin = StrokeJoin.round
        ..shader = ui.Gradient.linear(
          start,
          end,
          const [
            Color(0xE8B968F6),
            Color(0xFFF6E2FF),
            Color(0xFFFFFFFF),
          ],
          const [0.0, 0.52, 1.0],
        ),
    );
  }

  Path _buildLeftCrescent(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.60 * r)
      ..cubicTo(-0.52 * r, -0.60 * r, -0.75 * r, -0.32 * r, -0.75 * r, -0.02 * r)
      ..cubicTo(-0.75 * r, 0.28 * r, -0.46 * r, 0.45 * r, -0.06 * r, 0.40 * r)
      ..cubicTo(0.14 * r, 0.37 * r, 0.26 * r, 0.20 * r, 0.31 * r, 0.01 * r)
      ..cubicTo(0.12 * r, 0.13 * r, -0.16 * r, 0.12 * r, -0.33 * r, -0.05 * r)
      ..cubicTo(-0.48 * r, -0.22 * r, -0.42 * r, -0.48 * r, -0.08 * r, -0.60 * r)
      ..close();
  }

  Path _buildLeftRidgeLine(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.60 * r)
      ..cubicTo(-0.48 * r, -0.50 * r, -0.62 * r, -0.16 * r, -0.52 * r, 0.12 * r)
      ..cubicTo(-0.40 * r, 0.33 * r, 0.01 * r, 0.33 * r, 0.31 * r, 0.01 * r);
  }

  Path _buildLeftInnerFacet(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.60 * r)
      ..cubicTo(-0.48 * r, -0.50 * r, -0.62 * r, -0.16 * r, -0.52 * r, 0.12 * r)
      ..cubicTo(-0.40 * r, 0.33 * r, 0.01 * r, 0.33 * r, 0.31 * r, 0.01 * r)
      ..cubicTo(0.12 * r, 0.13 * r, -0.16 * r, 0.12 * r, -0.33 * r, -0.05 * r)
      ..cubicTo(-0.48 * r, -0.22 * r, -0.42 * r, -0.48 * r, -0.08 * r, -0.60 * r)
      ..close();
  }

  Path _buildRightCrescent(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.34 * r)
      ..cubicTo(0.20 * r, -0.52 * r, 0.56 * r, -0.46 * r, 0.70 * r, -0.18 * r)
      ..cubicTo(0.81 * r, 0.04 * r, 0.74 * r, 0.36 * r, 0.48 * r, 0.53 * r)
      ..cubicTo(0.22 * r, 0.69 * r, -0.12 * r, 0.65 * r, -0.35 * r, 0.53 * r)
      ..cubicTo(-0.06 * r, 0.52 * r, 0.24 * r, 0.40 * r, 0.38 * r, 0.19 * r)
      ..cubicTo(0.51 * r, -0.02 * r, 0.34 * r, -0.33 * r, -0.08 * r, -0.34 * r)
      ..close();
  }

  Path _buildRightRidgeLine(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.34 * r)
      ..cubicTo(0.28 * r, -0.42 * r, 0.57 * r, -0.18 * r, 0.57 * r, 0.10 * r)
      ..cubicTo(0.55 * r, 0.38 * r, 0.14 * r, 0.59 * r, -0.35 * r, 0.53 * r);
  }

  Path _buildRightInnerFacet(double r) {
    return Path()
      ..moveTo(-0.08 * r, -0.34 * r)
      ..cubicTo(0.28 * r, -0.42 * r, 0.57 * r, -0.18 * r, 0.57 * r, 0.10 * r)
      ..cubicTo(0.55 * r, 0.38 * r, 0.14 * r, 0.59 * r, -0.35 * r, 0.53 * r)
      ..cubicTo(-0.06 * r, 0.52 * r, 0.24 * r, 0.40 * r, 0.38 * r, 0.19 * r)
      ..cubicTo(0.51 * r, -0.02 * r, 0.34 * r, -0.33 * r, -0.08 * r, -0.34 * r)
      ..close();
  }

  @override
  bool shouldRepaint(covariant NoorOrbLogoPainter oldDelegate) => false;
}
