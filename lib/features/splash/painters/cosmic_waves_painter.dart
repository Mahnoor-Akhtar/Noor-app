import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the translucent purple silk waves at the bottom and side margins,
/// misty cosmic clouds, and soft diagonal nebula haze behind the orb.
class CosmicWavesPainter extends CustomPainter {
  CosmicWavesPainter({required Animation<double> repaint})
      : _animation = repaint,
        super(repaint: repaint);

  final Animation<double> _animation;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = _animation.value * 2.0 * math.pi;

    _paintDiagonalNebula(canvas, size, phase);
    _paintSideWisps(canvas, size, phase);
    _paintBottomWaves(canvas, size, phase);
  }

  void _paintDiagonalNebula(Canvas canvas, Size size, double phase) {
    final drift = math.sin(phase) * size.height * 0.005;

    final nebulaPath = Path()
      ..moveTo(-size.width * 0.08, size.height * 0.69 + drift)
      ..cubicTo(
        size.width * 0.24,
        size.height * 0.56 - drift,
        size.width * 0.64,
        size.height * 0.44 + drift,
        size.width * 1.08,
        size.height * 0.30 - drift,
      )
      ..lineTo(size.width * 1.08, size.height * 0.45)
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.59,
        size.width * 0.25,
        size.height * 0.71,
        -size.width * 0.08,
        size.height * 0.83,
      )
      ..close();

    final nebulaPaint = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.08)
      ..shader = ui.Gradient.linear(
        Offset(0, size.height * 0.75),
        Offset(size.width, size.height * 0.32),
        const [
          Color(0x286B19B8),
          Color(0x329328E6),
          Color(0x1E6012A8),
        ],
        const [0.0, 0.52, 1.0],
      );
    canvas.drawPath(nebulaPath, nebulaPaint);
  }

  void _paintSideWisps(Canvas canvas, Size size, double phase) {
    final w = size.width;
    final h = size.height;
    final dx = math.sin(phase) * w * 0.007;
    final dy = math.cos(phase) * h * 0.004;

    // Soft smoky upper-left veil (delicate mist without harsh edge strokes).
    final leftWisp = Path()
      ..moveTo(-w * 0.06, h * 0.04)
      ..cubicTo(
        w * 0.18 + dx,
        h * 0.11 + dy,
        w * 0.04 - dx,
        h * 0.21,
        w * 0.17 + dx,
        h * 0.29 - dy,
      )
      ..cubicTo(
        w * 0.23 + dx,
        h * 0.34,
        w * 0.08,
        h * 0.40 + dy,
        -w * 0.06,
        h * 0.45,
      )
      ..close();

    _drawMistyVeil(
      canvas,
      leftWisp,
      fillStart: Offset(0, h * 0.08),
      fillEnd: Offset(w * 0.24, h * 0.38),
      fillColors: const [
        Color(0x3C761BC0),
        Color(0x22490A80),
        Color(0x001D023A),
      ],
      blurSigma: w * 0.028,
    );

    // Soft smoky right-side veil feeding into the lower clouds.
    final rightWisp = Path()
      ..moveTo(w * 1.06, h * 0.23)
      ..cubicTo(
        w * 0.84 - dx,
        h * 0.33 + dy,
        w * 0.96 + dx,
        h * 0.44,
        w * 0.81 - dx,
        h * 0.54 - dy,
      )
      ..cubicTo(
        w * 0.72,
        h * 0.61,
        w * 0.88 + dx,
        h * 0.68,
        w * 1.06,
        h * 0.72,
      )
      ..close();

    _drawMistyVeil(
      canvas,
      rightWisp,
      fillStart: Offset(w, h * 0.28),
      fillEnd: Offset(w * 0.74, h * 0.65),
      fillColors: const [
        Color(0x407A1EC4),
        Color(0x244B0B84),
        Color(0x001B0236),
      ],
      blurSigma: w * 0.032,
    );
  }

  void _paintBottomWaves(Canvas canvas, Size size, double phase) {
    final w = size.width;
    final h = size.height;
    final drift = math.sin(phase) * w * 0.009;
    final heave = math.cos(phase) * h * 0.004;

    // Soft cloudy mist bed beneath the bottom silk ribbons (matches Splash.png).
    final mistBank = Path()
      ..moveTo(-w * 0.06, h * 0.77 + heave)
      ..cubicTo(
        w * 0.16 + drift,
        h * 0.80 - heave,
        w * 0.34,
        h * 0.90,
        w * 0.52 - drift,
        h * 0.93,
      )
      ..cubicTo(
        w * 0.70,
        h * 0.91 + heave,
        w * 0.86 + drift,
        h * 0.72,
        w * 1.06,
        h * 0.68 - heave,
      )
      ..lineTo(w * 1.06, h * 1.04)
      ..lineTo(-w * 0.06, h * 1.04)
      ..close();

    _drawMistyVeil(
      canvas,
      mistBank,
      fillStart: Offset(w * 0.5, h * 0.72),
      fillEnd: Offset(w * 0.5, h),
      fillColors: const [
        Color(0x4A7318BF),
        Color(0x6E43097A),
        Color(0x981A0335),
      ],
      blurSigma: w * 0.045,
    );

    // Back translucent purple silk wave sweeping from left shoulder across to high right crest.
    final ridgeBack = Path()
      ..moveTo(-w * 0.04, h * 0.78 + heave)
      ..cubicTo(
        w * 0.12 + drift,
        h * 0.81 - heave,
        w * 0.25,
        h * 0.87,
        w * 0.44 - drift,
        h * 0.95,
      )
      ..cubicTo(
        w * 0.62,
        h * 0.94 + heave,
        w * 0.79 + drift,
        h * 0.80,
        w * 1.04,
        h * 0.73 - heave,
      );
    final fillBack = Path.from(ridgeBack)
      ..lineTo(w * 1.04, h * 1.04)
      ..lineTo(-w * 0.04, h * 1.04)
      ..close();

    _drawMistyVeil(
      canvas,
      fillBack,
      fillStart: Offset(w * 0.5, h * 0.74),
      fillEnd: Offset(w * 0.5, h),
      fillColors: const [
        Color(0x469838E8),
        Color(0x6A4E0D8A),
        Color(0xA6190334),
      ],
      blurSigma: w * 0.018,
      ridgePath: ridgeBack,
      ridgeColor: const Color(0x52B85EFF),
      ridgeWidth: 1.5,
    );

    // Mid translucent ribbon wave with undulating crests on left and right.
    final ridgeMid = Path()
      ..moveTo(-w * 0.04, h * 0.83 - heave)
      ..cubicTo(
        w * 0.14 - drift,
        h * 0.83 + heave,
        w * 0.24 + drift,
        h * 0.96,
        w * 0.46,
        h * 0.99 - heave,
      )
      ..cubicTo(
        w * 0.66 - drift,
        h * 0.95,
        w * 0.78 + drift,
        h * 0.79 + heave,
        w * 1.04,
        h * 0.81,
      );
    final fillMid = Path.from(ridgeMid)
      ..lineTo(w * 1.04, h * 1.04)
      ..lineTo(-w * 0.04, h * 1.04)
      ..close();

    _drawMistyVeil(
      canvas,
      fillMid,
      fillStart: Offset(w * 0.5, h * 0.79),
      fillEnd: Offset(w * 0.5, h),
      fillColors: const [
        Color(0x52AD46FA),
        Color(0x7C5A109C),
        Color(0xB81E043E),
      ],
      blurSigma: w * 0.012,
      ridgePath: ridgeMid,
      ridgeColor: const Color(0x6CE094FF),
      ridgeWidth: 1.7,
    );

    // Foreground bright silk veil with crisscrossing highlights along the bottom edge.
    final ridgeFront = Path()
      ..moveTo(-w * 0.04, h * 0.93 + heave)
      ..cubicTo(
        w * 0.15 + drift,
        h * 0.88 - heave,
        w * 0.28,
        h * 0.97 + heave,
        w * 0.48 - drift,
        h * 0.96,
      )
      ..cubicTo(
        w * 0.66 + drift,
        h * 0.95 - heave,
        w * 0.83 - drift,
        h * 0.86 + heave,
        w * 1.04,
        h * 0.88,
      );
    final fillFront = Path.from(ridgeFront)
      ..lineTo(w * 1.04, h * 1.04)
      ..lineTo(-w * 0.04, h * 1.04)
      ..close();

    _drawMistyVeil(
      canvas,
      fillFront,
      fillStart: Offset(w * 0.5, h * 0.86),
      fillEnd: Offset(w * 0.5, h),
      fillColors: const [
        Color(0x58B84FFF),
        Color(0x886214A6),
        Color(0xCC210544),
      ],
      blurSigma: w * 0.008,
      ridgePath: ridgeFront,
      ridgeColor: const Color(0x84EAAEFF),
      ridgeWidth: 1.9,
    );

    // Subtle crossing secondary silk highlight near the bottom trough (as seen in Splash.png).
    final crossCrest = Path()
      ..moveTo(w * 0.02, h * 0.99)
      ..cubicTo(
        w * 0.20 + drift,
        h * 0.93 + heave,
        w * 0.38 - drift,
        h * 0.99,
        w * 0.62 + drift,
        h * 0.95 - heave,
      )
      ..cubicTo(
        w * 0.78,
        h * 0.92,
        w * 0.91 - drift,
        h * 0.95,
        w * 1.04,
        h * 0.93,
      );

    canvas.drawPath(
      crossCrest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..color = const Color(0x389A34EC)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      crossCrest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0x6ADCA2FF),
    );
  }

  void _drawMistyVeil(
    Canvas canvas,
    Path fillPath, {
    required Offset fillStart,
    required Offset fillEnd,
    required List<Color> fillColors,
    required double blurSigma,
    Path? ridgePath,
    Color? ridgeColor,
    double ridgeWidth = 1.6,
  }) {
    final fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        fillStart,
        fillEnd,
        fillColors,
        const [0.0, 0.52, 1.0],
      );
    if (blurSigma > 2.5) {
      fillPaint.maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma);
    }
    canvas.drawPath(fillPath, fillPaint);

    if (ridgePath != null && ridgeColor != null) {
      canvas.drawPath(
        ridgePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ridgeWidth * 3.8
          ..color = ridgeColor.withValues(alpha: ridgeColor.a * 0.38)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawPath(
        ridgePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ridgeWidth
          ..color = ridgeColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CosmicWavesPainter oldDelegate) => false;
}
