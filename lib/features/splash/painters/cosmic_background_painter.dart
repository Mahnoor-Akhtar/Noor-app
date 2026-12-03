import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'splash_layout.dart';

/// Paints the static deep cosmic purple background, top volumetric light beam,
/// and the symmetrical scalloped Islamic arch framing the upper scene.
class CosmicBackgroundPainter extends CustomPainter {
  const CosmicBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final layout = SplashLayout.fromSize(size);
    final rect = Offset.zero & size;

    // 1. Base deep cosmic purple sky (richer dark obsidian-violet edges).
    final basePaint = Paint()
      ..shader = ui.Gradient.radial(
        layout.orbCenter,
        size.longestSide * 0.72,
        const [
          Color(0xFF260452),
          Color(0xFF13012E),
          Color(0xFF0A001B),
          Color(0xFF060013),
        ],
        const [0.0, 0.34, 0.68, 1.0],
      );
    canvas.drawRect(rect, basePaint);

    // 2. Subtle vertical mid-screen atmospheric violet wash.
    final midGlowPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(size.width * 0.5, 0),
        Offset(size.width * 0.5, size.height),
        const [
          Color(0x52420680),
          Color(0x222C035A),
          Color(0x00100026),
          Color(0x2A200244),
        ],
        const [0.0, 0.30, 0.72, 1.0],
      );
    canvas.drawRect(rect, midGlowPaint);

    // 3. Top-center volumetric light beam descending toward the orb.
    _paintTopLightBeam(canvas, size, layout);

    // 4. Symmetrical double-contour scalloped Islamic arch.
    _paintScallopedArch(canvas, size, layout);
  }

  void _paintTopLightBeam(Canvas canvas, Size size, SplashLayout layout) {
    final cx = size.width * 0.5;
    final beamEndY = layout.orbCenter.dy - layout.orbRadius * 0.35;

    final beamPath = Path()
      ..moveTo(cx - size.width * 0.13, 0)
      ..lineTo(cx + size.width * 0.13, 0)
      ..lineTo(cx + layout.orbRadius * 0.85, beamEndY)
      ..lineTo(cx - layout.orbRadius * 0.85, beamEndY)
      ..close();

    final beamPaint = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.065)
      ..shader = ui.Gradient.linear(
        Offset(cx, 0),
        Offset(cx, beamEndY),
        const [
          Color(0x64B23EE7),
          Color(0x306A10B2),
          Color(0x002B0252),
        ],
        const [0.0, 0.52, 1.0],
      );
    canvas.drawPath(beamPath, beamPaint);

    // Volumetric light rays fanning softly down from the top center.
    const rayAngles = [-0.26, -0.15, -0.07, 0.0, 0.07, 0.16, 0.27];
    for (var i = 0; i < rayAngles.length; i++) {
      final angle = rayAngles[i];
      final length = size.height * (0.29 + (i % 2) * 0.08);
      final spread = size.width * (i == 3 ? 0.042 : 0.024);
      final tipX = cx + math.sin(angle) * length;
      final tipY = math.cos(angle) * length;

      final rayPath = Path()
        ..moveTo(cx - spread * 0.25, 0)
        ..lineTo(cx + spread * 0.25, 0)
        ..lineTo(tipX + spread, tipY)
        ..lineTo(tipX - spread, tipY)
        ..close();

      final rayPaint = Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.022)
        ..shader = ui.Gradient.linear(
          Offset(cx, 0),
          Offset(tipX, tipY),
          [
            Color.fromARGB(i == 3 ? 76 : 38, 214, 134, 255),
            const Color(0x008A2BE2),
          ],
        );
      canvas.drawPath(rayPath, rayPaint);
    }

    // Soft radiant apex bloom.
    final crownGlow = Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(
        Offset(cx, 0),
        size.width * 0.22,
        const [
          Color(0xCCF2C2FF),
          Color(0x78B23EE7),
          Color(0x245A0AA6),
          Color(0x00000000),
        ],
        const [0.0, 0.26, 0.62, 1.0],
      );
    canvas.drawCircle(Offset(cx, 0), size.width * 0.22, crownGlow);
  }

  void _paintScallopedArch(Canvas canvas, Size size, SplashLayout layout) {
    final outerPath = _buildArchPath(size, layout, inset: 0.0);
    final innerOffset = math.max(3.2, size.width * 0.0085);
    final innerPath = _buildArchPath(size, layout, inset: innerOffset);

    final strokeGradient = ui.Gradient.linear(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height * 0.38),
      const [
        Color(0xD8EFA8FF),
        Color(0x9C9240CC),
        Color(0x42521688),
        Color(0x002B0650),
      ],
      const [0.0, 0.28, 0.65, 1.0],
    );

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
      ..shader = ui.Gradient.linear(
        Offset(size.width * 0.5, 0),
        Offset(size.width * 0.5, size.height * 0.34),
        const [
          Color(0x68D674FF),
          Color(0x28761EB8),
          Color(0x002B0650),
        ],
        const [0.0, 0.45, 1.0],
      );
    canvas.drawPath(outerPath, glowPaint);

    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = strokeGradient;
    canvas.drawPath(outerPath, outerPaint);

    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = ui.Gradient.linear(
        Offset(size.width * 0.5, 0),
        Offset(size.width * 0.5, size.height * 0.35),
        const [
          Color(0x98DC9CFF),
          Color(0x557C2CB5),
          Color(0x002B0650),
        ],
        const [0.0, 0.45, 1.0],
      );
    canvas.drawPath(innerPath, innerPaint);
  }

  Path _buildArchPath(
    Size size,
    SplashLayout layout, {
    required double inset,
  }) {
    final cx = size.width * 0.5;
    final hw = layout.archHalfWidth - inset;
    final h = size.height;

    double lx(double t) => cx - hw * t;
    double rx(double t) => cx + hw * t;
    double py(double yFrac) => h * yFrac + inset * 0.9;

    final bottomY = h * 0.39;

    return Path()
      // Left pillar ascending to springer.
      ..moveTo(lx(1.0), bottomY)
      ..lineTo(lx(1.0), py(0.168))
      // Scallop 1 (lower lobe).
      ..cubicTo(
        lx(0.995),
        py(0.118),
        lx(0.860),
        py(0.088),
        lx(0.710),
        py(0.098),
      )
      // Scallop 2 (middle lobe).
      ..cubicTo(
        lx(0.690),
        py(0.052),
        lx(0.530),
        py(0.025),
        lx(0.360),
        py(0.036),
      )
      // Scallop 3 (broad crown arch rising smoothly across the top edge).
      ..cubicTo(
        lx(0.340),
        py(-0.008),
        lx(0.180),
        py(-0.022),
        cx,
        py(-0.018),
      )
      // Mirrored right side.
      ..cubicTo(
        rx(0.180),
        py(-0.022),
        rx(0.340),
        py(-0.008),
        rx(0.360),
        py(0.036),
      )
      ..cubicTo(
        rx(0.530),
        py(0.025),
        rx(0.690),
        py(0.052),
        rx(0.710),
        py(0.098),
      )
      ..cubicTo(
        rx(0.860),
        py(0.088),
        rx(0.995),
        py(0.118),
        rx(1.0),
        py(0.168),
      )
      ..lineTo(rx(1.0), bottomY);
  }

  @override
  bool shouldRepaint(covariant CosmicBackgroundPainter oldDelegate) => false;
}
