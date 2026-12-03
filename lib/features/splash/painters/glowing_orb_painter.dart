import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'splash_layout.dart';

/// Paints the large glowing circular glass orb in the center of the screen
/// with radial cosmic rays, deep crystal glass interior, specular rim flares,
/// and a smooth breathing/glowing animation.
class GlowingOrbPainter extends CustomPainter {
  GlowingOrbPainter({required Animation<double> repaint})
      : _animation = repaint,
        super(repaint: repaint);

  final Animation<double> _animation;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = SplashLayout.fromSize(size);
    final t = _animation.value.clamp(0.0, 1.0);
    final phase = t * 2.0 * math.pi;

    // Gentle breathing swell rising into the interlock moment and settling
    // smoothly back to the resting reference state during the final hold.
    final breathWindow = ((t - 0.10) / 0.80).clamp(0.0, 1.0);
    final breathCurve = math.sin(math.pi * breathWindow);
    final breath = 0.25 + 0.75 * breathCurve;
    final center = layout.orbCenter;
    final radius = layout.orbRadius * (1.0 + 0.018 * breathCurve);

    _paintOuterAuraAndRays(canvas, center, radius, breath, phase);
    _paintGlassInterior(canvas, center, radius, breath);
    _paintGlassRimAndFlares(canvas, center, radius, breath);
  }

  void _paintOuterAuraAndRays(
    Canvas canvas,
    Offset center,
    double radius,
    double breath,
    double phase,
  ) {
    final auraRadius = radius * (1.85 + 0.08 * breath);
    final auraPaint = Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(
        center,
        auraRadius,
        [
          Color.fromARGB((188 + 30 * breath).round(), 162, 34, 248),
          Color.fromARGB((135 + 24 * breath).round(), 135, 14, 213),
          Color.fromARGB((52 + 12 * breath).round(), 70, 4, 128),
          const Color(0x001A0038),
        ],
        const [0.44, 0.58, 0.78, 1.0],
      );
    canvas.drawCircle(center, auraRadius, auraPaint);

    // Crisp cosmic radial rays fanning behind the orb (strongest top & bottom).
    const rayCount = 34;
    final rayDrift = math.sin(phase) * 0.03;
    for (var i = 0; i < rayCount; i++) {
      final baseAngle = (i / rayCount) * 2.0 * math.pi + rayDrift;
      final verticalBias =
          0.45 + 0.55 * math.pow(math.sin(baseAngle).abs(), 1.5);
      final rayLength = radius * (1.42 + (i % 3) * 0.16 + 0.05 * breath);
      final halfAngle = i.isEven ? 0.028 : 0.016;

      final rayPath = Path()
        ..moveTo(
          center.dx + math.cos(baseAngle - halfAngle * 0.4) * radius * 0.90,
          center.dy + math.sin(baseAngle - halfAngle * 0.4) * radius * 0.90,
        )
        ..lineTo(
          center.dx + math.cos(baseAngle - halfAngle) * rayLength,
          center.dy + math.sin(baseAngle - halfAngle) * rayLength,
        )
        ..lineTo(
          center.dx + math.cos(baseAngle + halfAngle) * rayLength,
          center.dy + math.sin(baseAngle + halfAngle) * rayLength,
        )
        ..lineTo(
          center.dx + math.cos(baseAngle + halfAngle * 0.4) * radius * 0.90,
          center.dy + math.sin(baseAngle + halfAngle * 0.4) * radius * 0.90,
        )
        ..close();

      final rayAlpha =
          ((i.isEven ? 42 : 24) * verticalBias * (0.85 + 0.15 * breath))
              .round()
              .clamp(0, 255);
      final rayPaint = Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.032)
        ..shader = ui.Gradient.radial(
          center,
          rayLength,
          [
            Color.fromARGB(rayAlpha, 218, 120, 255),
            const Color(0x00870ED5),
          ],
          const [0.48, 1.0],
        );
      canvas.drawPath(rayPath, rayPaint);
    }
  }

  void _paintGlassInterior(
    Canvas canvas,
    Offset center,
    double radius,
    double breath,
  ) {
    // Rich deep cosmic purple glass interior so the pearlescent moons pop.
    final interiorPaint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        radius,
        [
          const Color(0xDC1B043D),
          const Color(0xCC350F69),
          Color.fromARGB((184 + 16 * breath).round(), 88, 38, 142),
          Color.fromARGB((220 + 18 * breath).round(), 162, 92, 224),
        ],
        const [0.0, 0.56, 0.87, 1.0],
      );
    canvas.drawCircle(center, radius, interiorPaint);

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );

    // Subtle frosted internal sheen along upper-left & lower-right walls.
    final topLeftHighlight = Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(
        center + Offset(-radius * 0.46, -radius * 0.46),
        radius * 0.84,
        [
          Color.fromARGB((36 + 12 * breath).round(), 238, 196, 255),
          const Color(0x00B866FF),
        ],
      );
    canvas.drawCircle(center, radius, topLeftHighlight);

    final bottomRightBounce = Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(
        center + Offset(radius * 0.50, radius * 0.50),
        radius * 0.72,
        [
          Color.fromARGB((28 + 10 * breath).round(), 202, 130, 255),
          const Color(0x007E22CE),
        ],
      );
    canvas.drawCircle(center, radius, bottomRightBounce);

    // Inner curved glass wall bevel ring.
    final innerBevelPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, radius * 0.022)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.015)
      ..shader = ui.Gradient.sweep(
        center,
        const [
          Color(0x44E9B4FF),
          Color(0x88FFFFFF),
          Color(0x38A036F0),
          Color(0x99FFFFFF),
          Color(0x44E9B4FF),
        ],
        const [0.0, 0.25, 0.50, 0.75, 1.0],
      );
    canvas.drawCircle(center, radius * 0.952, innerBevelPaint);

    canvas.restore();
  }

  void _paintGlassRimAndFlares(
    Canvas canvas,
    Offset center,
    double radius,
    double breath,
  ) {
    final rimGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(4.5, radius * 0.04)
      ..blendMode = BlendMode.plus
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.036)
      ..color = Color.fromARGB((185 + 36 * breath).round(), 206, 92, 255);
    canvas.drawCircle(center, radius, rimGlowPaint);

    final rimStrokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, radius * 0.011)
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
      );
    canvas.drawCircle(center, radius, rimStrokePaint);

    // Tighter, tangentially elongated specular flares along the glass rim.
    const hotspots = [
      _RimHotspot(-math.pi / 2, 1.00), // Top 12 o'clock
      _RimHotspot(-math.pi / 4.2, 0.85), // Upper-right ~1:30
      _RimHotspot(math.pi, 0.92), // Left 9 o'clock
      _RimHotspot(math.pi * 0.72, 0.72), // Lower-left ~7:30
      _RimHotspot(math.pi / 2, 0.96), // Bottom 6 o'clock
      _RimHotspot(0.08, 0.62), // Right ~3 o'clock
    ];

    for (final spot in hotspots) {
      final pos = Offset(
        center.dx + math.cos(spot.angle) * radius,
        center.dy + math.sin(spot.angle) * radius,
      );
      final flareR = radius * 0.105 * spot.strength * (0.94 + 0.12 * breath);

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(spot.angle + math.pi / 2);
      canvas.scale(1.45, 0.72);

      final flarePaint = Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset.zero,
          flareR,
          [
            Color.fromARGB((245 * spot.strength).round(), 255, 252, 255),
            Color.fromARGB((180 * spot.strength).round(), 238, 148, 255),
            const Color(0x00B23EE7),
          ],
          const [0.0, 0.32, 1.0],
        );
      canvas.drawCircle(Offset.zero, flareR, flarePaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant GlowingOrbPainter oldDelegate) => false;
}

class _RimHotspot {
  const _RimHotspot(this.angle, this.strength);

  final double angle;
  final double strength;
}
