import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'level_map_layout.dart';

/// Paints the scrollable 9-level cosmic track below the Level 10 horizon:
/// - Continuous twinkling stars, nebula washes, and glowing particles
/// - Slowly drifting purple clouds along edges and bottom + corner foliage
/// - Glowing concentric platform & upward rays beneath the active level
/// - Continuous glowing S-path connecting Level 1 -> Level 9 -> Level 10
class LevelMapAmbientPainter extends CustomPainter {
  LevelMapAmbientPainter({
    required this.activeLevel,
    required this.bottomZoneHeight,
    required Animation<double> ambientAnimation,
  })  : _ambientAnimation = ambientAnimation,
        _stars = _generateStars(),
        _particles = _generateParticles(),
        super(repaint: ambientAnimation);

  final int activeLevel;
  final double bottomZoneHeight;
  final Animation<double> _ambientAnimation;
  final List<_MapStar> _stars;
  final List<_MapParticle> _particles;

  Size? _cachedSize;
  double? _cachedBottomZone;
  LevelMapLayout? _cachedLayout;
  ui.PathMetric? _cachedPathMetric;

  LevelMapLayout _layoutFor(Size size) {
    if (_cachedSize == size &&
        _cachedBottomZone == bottomZoneHeight &&
        _cachedLayout != null) {
      return _cachedLayout!;
    }
    final layout = LevelMapLayout.fromSize(
      size,
      bottomZoneHeight: bottomZoneHeight,
    );
    final metrics = layout.windingPath.computeMetrics().toList();
    _cachedSize = size;
    _cachedBottomZone = bottomZoneHeight;
    _cachedLayout = layout;
    _cachedPathMetric = metrics.isEmpty ? null : metrics.first;
    return layout;
  }

  static List<_MapStar> _generateStars() {
    final rng = math.Random(52891);
    const palette = [
      Color(0xFFFFFFFF),
      Color(0xFFF3D4FF),
      Color(0xFFD69EFF),
      Color(0xFFFFDDF2),
    ];

    return List<_MapStar>.generate(340, (i) {
      return _MapStar(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.40 + rng.nextDouble() * 0.90,
        baseAlpha: 0.28 + rng.nextDouble() * 0.66,
        phase: rng.nextDouble() * math.pi * 2.0,
        harmonic: 1 + (i % 3),
        color: palette[i % palette.length],
      );
    });
  }

  static List<_MapParticle> _generateParticles() {
    final rng = math.Random(19483);
    const palette = [
      Color(0xFFFBE2FF),
      Color(0xFFCD78FF),
      Color(0xFFFFC4EA),
      Color(0xFFFFFFFF),
    ];

    return List<_MapParticle>.generate(140, (i) {
      return _MapParticle(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        radius: 0.55 + rng.nextDouble() * 1.40,
        baseAlpha: 0.24 + rng.nextDouble() * 0.56,
        phase: rng.nextDouble() * math.pi * 2.0,
        harmonic: 1 + (i % 2),
        drift: 1.5 + rng.nextDouble() * 2.6,
        color: palette[i % palette.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final layout = _layoutFor(size);
    final t = _ambientAnimation.value;
    final twoPiT = t * 2.0 * math.pi;
    final breath = 0.5 + 0.5 * math.sin(twoPiT * 2.0);

    // 1. Subtle nebula washes along the track.
    _paintNebulaWashes(canvas, size);

    // 2. Stars & glowing particles spanning the track.
    _paintStarsAndParticles(canvas, size, twoPiT);

    // 3. Continuous drifting purple edge clouds & bottom cloud banks + leaves.
    _paintEdgeClouds(canvas, size, twoPiT);
    _paintBottomCloudsAndLeaves(canvas, size, twoPiT);

    // 4. Glowing concentric platform & upward rays beneath the active level.
    if (activeLevel >= 1 && activeLevel <= layout.nodes.length) {
      final activeNode = layout.nodes[activeLevel - 1];
      _paintActivePlatform(
        canvas,
        center: Offset(
          activeNode.center.dx,
          activeNode.center.dy + activeNode.radius * 1.05,
        ),
        rx: activeNode.radius * 1.78,
        ry: activeNode.radius * 0.36,
        breath: breath,
      );
    }

    // 5. Continuous winding S-path from Level 1 -> Level 9 -> Level 10 chest.
    _paintWindingPath(canvas, layout, t, breath);
  }

  void _paintNebulaWashes(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    for (var i = 0; i < 7; i++) {
      final ny = h * ((i + 0.5) / 7.0);
      final nx = i.isEven ? w * 0.35 : w * 0.65;
      final nebulaRect = Rect.fromCenter(
        center: Offset(nx, ny),
        width: w * 1.05,
        height: w * 0.68,
      );
      canvas.drawOval(
        nebulaRect,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.12)
          ..shader = ui.Gradient.radial(
            nebulaRect.center,
            w * 0.50,
            const [
              Color(0x286416B8),
              Color(0x14420A82),
              Color(0x00000000),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }
  }

  void _paintStarsAndParticles(Canvas canvas, Size size, double twoPiT) {
    final dotPaint = Paint()..style = PaintingStyle.fill;
    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);

    for (final star in _stars) {
      final twinkle =
          0.62 + 0.38 * math.sin(twoPiT * star.harmonic + star.phase);
      dotPaint.color = star.color.withValues(
        alpha: (star.baseAlpha * twinkle).clamp(0.0, 1.0),
      );
      canvas.drawCircle(
        Offset(star.nx * size.width, star.ny * size.height),
        star.radius,
        dotPaint,
      );
    }

    for (final mote in _particles) {
      final angle = twoPiT * mote.harmonic + mote.phase;
      final twinkle = 0.55 + 0.45 * math.sin(angle);
      final pos = Offset(
        mote.nx * size.width + math.cos(angle) * mote.drift,
        mote.ny * size.height + math.sin(angle * 0.5 + mote.phase) * mote.drift,
      );
      final alpha = (mote.baseAlpha * twinkle).clamp(0.0, 1.0);
      if (mote.radius > 1.25) {
        glowPaint.color = mote.color.withValues(alpha: alpha * 0.55);
        canvas.drawCircle(pos, mote.radius * 1.9, glowPaint);
      }
      dotPaint.color = mote.color.withValues(alpha: alpha);
      canvas.drawCircle(pos, mote.radius, dotPaint);
    }

    final w = size.width;
    final h = size.height;
    const flareCoords = [
      (0.185, 0.060, 0.013, 0.2),
      (0.815, 0.125, 0.014, 1.1),
      (0.115, 0.210, 0.013, 2.5),
      (0.840, 0.285, 0.012, 3.8),
      (0.160, 0.375, 0.014, 1.4),
      (0.835, 0.455, 0.013, 4.1),
      (0.130, 0.540, 0.012, 2.9),
      (0.855, 0.625, 0.014, 0.8),
      (0.145, 0.715, 0.013, 3.6),
      (0.830, 0.805, 0.014, 4.7),
      (0.155, 0.875, 0.013, 1.9),
      (0.475, 0.915, 0.011, 5.1),
    ];
    for (final f in flareCoords) {
      final pulse = 0.78 + 0.22 * math.sin(twoPiT + f.$4);
      _paintFourPointFlare(
        canvas,
        Offset(w * f.$1, h * f.$2),
        w * f.$3 * pulse,
        pulse,
      );
    }
  }

  void _paintFourPointFlare(
    Canvas canvas,
    Offset center,
    double radius,
    double intensity,
  ) {
    canvas.drawCircle(
      center,
      radius * 1.2,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          radius * 1.2,
          [
            Color.fromARGB((185 * intensity).round(), 255, 224, 255),
            Color.fromARGB((95 * intensity).round(), 202, 102, 255),
            const Color(0x008A2BE2),
          ],
          const [0.0, 0.35, 1.0],
        ),
    );

    final cw = radius * 0.06;
    final starPath = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx + cw, center.dy - cw, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx + cw, center.dy + cw, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx - cw, center.dy + cw, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx - cw, center.dy - cw, center.dx, center.dy - radius)
      ..close();

    canvas.drawPath(
      starPath,
      Paint()
        ..blendMode = BlendMode.plus
        ..color = Colors.white.withValues(alpha: 0.94 * intensity),
    );
  }

  void _paintEdgeClouds(Canvas canvas, Size size, double twoPiT) {
    final w = size.width;
    final h = size.height;
    final dx = math.sin(twoPiT) * w * 0.010;
    final dy = math.cos(twoPiT) * 3.5;

    final bodyStart = 90.0;
    final bodyEnd = h - 220.0;
    const bankCount = 9;
    for (var i = 0; i < bankCount; i++) {
      final y = ui.lerpDouble(bodyStart, bodyEnd, i / (bankCount - 1))!;
      final isLeft = i.isEven;
      final baseX = isLeft ? -0.02 : 1.02;
      final innerX = isLeft ? 0.07 : 0.93;
      final shift = isLeft ? dx : -dx;
      final angle = isLeft ? -0.5 : -2.5;

      _paintCloudPuff(
        canvas,
        Offset(w * baseX + shift, y + dy),
        w * 0.135,
        highlightAngle: angle,
        bright: false,
      );
      _paintCloudPuff(
        canvas,
        Offset(w * innerX + shift, y + w * 0.08 - dy),
        w * 0.11,
        highlightAngle: angle,
        bright: false,
      );
    }
  }

  void _paintBottomCloudsAndLeaves(Canvas canvas, Size size, double twoPiT) {
    final w = size.width;
    final h = size.height;
    final drift = math.sin(twoPiT) * w * 0.008;
    final scaleBase = math.min(w, 460.0);

    final backY = h - scaleBase * 0.16;
    const bottomBack = [
      (0.04, -0.06, 0.17),
      (0.18, -0.04, 0.15),
      (0.32, 0.00, 0.15),
      (0.50, 0.03, 0.16),
      (0.68, 0.00, 0.15),
      (0.83, -0.05, 0.16),
      (0.96, -0.08, 0.16),
    ];
    for (var i = 0; i < bottomBack.length; i++) {
      final c = bottomBack[i];
      _paintCloudPuff(
        canvas,
        Offset(
          w * c.$1 + (i.isEven ? drift : -drift),
          backY + scaleBase * c.$2,
        ),
        w * c.$3,
        highlightAngle: -math.pi / 2,
        bright: true,
      );
    }

    final frontY = h - scaleBase * 0.04;
    const bottomFront = [
      (0.08, 0.00, 0.17),
      (0.24, 0.02, 0.16),
      (0.42, 0.03, 0.15),
      (0.58, 0.03, 0.15),
      (0.76, 0.02, 0.16),
      (0.92, -0.01, 0.17),
    ];
    for (var i = 0; i < bottomFront.length; i++) {
      final c = bottomFront[i];
      _paintCloudPuff(
        canvas,
        Offset(
          w * c.$1 + (i.isOdd ? drift : -drift),
          frontY + scaleBase * c.$2,
        ),
        w * c.$3,
        highlightAngle: -math.pi / 2,
        bright: true,
      );
    }

    final leafPaint = Paint()..color = const Color(0xF00B011C);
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
          ..quadraticBezierTo(
            -w * s.$3,
            -scaleBase * s.$2 * 0.45,
            0,
            -scaleBase * s.$2,
          )
          ..quadraticBezierTo(
            w * s.$3,
            -scaleBase * s.$2 * 0.45,
            0,
            0,
          )
          ..close();
        canvas.drawPath(leaf, leafPaint);
        canvas.restore();
      }
    }

    drawLeafSprig(Offset(-w * 0.01, h + 4), const [
      (0.22, 0.25, 0.025),
      (0.44, 0.31, 0.028),
      (0.68, 0.26, 0.026),
      (0.94, 0.22, 0.022),
      (1.18, 0.18, 0.019),
    ]);
    drawLeafSprig(Offset(w * 0.12, h + 6), const [
      (-0.18, 0.20, 0.022),
      (0.14, 0.24, 0.024),
      (0.42, 0.19, 0.020),
    ]);
    drawLeafSprig(Offset(w * 1.01, h + 4), const [
      (-0.24, 0.25, 0.025),
      (-0.48, 0.30, 0.027),
      (-0.74, 0.24, 0.024),
      (-1.02, 0.20, 0.021),
    ]);
    drawLeafSprig(Offset(w * 0.88, h + 6), const [
      (0.12, 0.18, 0.020),
      (-0.16, 0.21, 0.022),
    ]);
  }

  void _paintCloudPuff(
    Canvas canvas,
    Offset center,
    double radius, {
    required double highlightAngle,
    required bool bright,
  }) {
    final rimOffset = Offset(
      math.cos(highlightAngle) * radius * 0.32,
      math.sin(highlightAngle) * radius * 0.32,
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.16)
        ..shader = ui.Gradient.radial(
          center + rimOffset,
          radius * 1.18,
          bright
              ? const [
                  Color(0xDD9A36F2),
                  Color(0xEB57149E),
                  Color(0xF5210548),
                ]
              : const [
                  Color(0xC86B22BE),
                  Color(0xE0370B72),
                  Color(0xF012022E),
                ],
          const [0.0, 0.50, 1.0],
        ),
    );
  }

  void _paintActivePlatform(
    Canvas canvas, {
    required Offset center,
    required double rx,
    required double ry,
    required double breath,
  }) {
    final fanPath = Path()
      ..moveTo(center.dx - rx * 0.85, center.dy)
      ..lineTo(center.dx - rx * 1.25, center.dy - rx * 0.95)
      ..lineTo(center.dx + rx * 1.25, center.dy - rx * 0.95)
      ..lineTo(center.dx + rx * 0.85, center.dy)
      ..close();

    canvas.drawPath(
      fanPath,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, rx * 0.25)
        ..shader = ui.Gradient.linear(
          center,
          center - Offset(0, rx * 0.95),
          [
            Color.fromARGB((135 + 40 * breath).round(), 196, 86, 255),
            const Color(0x00870ED5),
          ],
        ),
    );

    for (final factor in [1.0, 0.74, 0.48]) {
      final rect = Rect.fromCenter(
        center: center,
        width: rx * 2.0 * factor,
        height: ry * 2.0 * factor,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2 * factor + 1.0
          ..blendMode = BlendMode.plus
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
          ..color = Color.fromARGB(
            ((145 + 45 * breath) * factor).round().clamp(0, 255),
            210,
            105,
            255,
          ),
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = const Color(0xE8F6D4FF),
      );
    }

    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 0.92, height: ry * 0.92),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center,
          rx * 0.48,
          [
            Color.fromARGB((160 + 40 * breath).round(), 248, 210, 255),
            const Color(0x44A22CF5),
            const Color(0x00000000),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  void _paintWindingPath(
    Canvas canvas,
    LevelMapLayout layout,
    double t,
    double breath,
  ) {
    final path = layout.windingPath;

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15.0
        ..strokeCap = StrokeCap.round
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.5)
        ..color = Color.fromARGB((128 + 30 * breath).round(), 168, 46, 255),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5)
        ..color = const Color(0xE0DA78FF),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFCEEFF),
    );

    final metric = _cachedPathMetric;
    if (metric == null || metric.length <= 0) return;

    final totalLen = metric.length;
    final pulseLen = totalLen * 0.045;
    for (final offsetFrac in [0.0, 0.25, 0.50, 0.75]) {
      final pulseHead = ((t * 2.0 + offsetFrac) % 1.0) * totalLen;
      final start = (pulseHead - pulseLen).clamp(0.0, totalLen);
      final end = pulseHead.clamp(0.0, totalLen);
      if (end > start) {
        canvas.drawPath(
          metric.extractPath(start, end),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8.5
            ..strokeCap = StrokeCap.round
            ..blendMode = BlendMode.plus
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0)
            ..color = const Color(0xBBFFFFFF),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant LevelMapAmbientPainter oldDelegate) =>
      oldDelegate.activeLevel != activeLevel ||
      oldDelegate.bottomZoneHeight != bottomZoneHeight;
}

class _MapStar {
  const _MapStar({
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

class _MapParticle {
  const _MapParticle({
    required this.nx,
    required this.ny,
    required this.radius,
    required this.baseAlpha,
    required this.phase,
    required this.harmonic,
    required this.drift,
    required this.color,
  });

  final double nx;
  final double ny;
  final double radius;
  final double baseAlpha;
  final double phase;
  final int harmonic;
  final double drift;
  final Color color;
}
