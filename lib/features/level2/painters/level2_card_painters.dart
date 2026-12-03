import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Builds the main Level 2 arch-crowned card [Path] matching `assets/2.png`.
Path buildLevel2MainArchPath(
  Size size, {
  required double archRise,
  double cornerRadius = 26.0,
}) {
  final w = size.width;
  final h = size.height;
  final cx = w * 0.5;
  final archHalfW = math.min(w * 0.28, 108.0);
  final r = math.min(cornerRadius, w * 0.12);
  final shoulderY = archRise;

  return Path()
    ..moveTo(r, shoulderY)
    ..lineTo(cx - archHalfW, shoulderY)
    ..cubicTo(
      cx - archHalfW * 0.88,
      shoulderY * 0.48,
      cx - archHalfW * 0.34,
      shoulderY * 0.34,
      cx,
      0,
    )
    ..cubicTo(
      cx + archHalfW * 0.34,
      shoulderY * 0.34,
      cx + archHalfW * 0.88,
      shoulderY * 0.48,
      cx + archHalfW,
      shoulderY,
    )
    ..lineTo(w - r, shoulderY)
    ..quadraticBezierTo(w, shoulderY, w, shoulderY + r)
    ..lineTo(w, h - r)
    ..quadraticBezierTo(w, h, w - r, h)
    ..lineTo(r, h)
    ..quadraticBezierTo(0, h, 0, h - r)
    ..lineTo(0, shoulderY + r)
    ..quadraticBezierTo(0, shoulderY, r, shoulderY)
    ..close();
}

/// Clips child glassmorphism blur strictly to the arch-crowned card outline.
class Level2ArchCardClipper extends CustomClipper<Path> {
  const Level2ArchCardClipper({required this.archRise});

  final double archRise;

  @override
  Path getClip(Size size) => buildLevel2MainArchPath(size, archRise: archRise);

  @override
  bool shouldReclip(covariant Level2ArchCardClipper oldClipper) =>
      oldClipper.archRise != archRise;
}

/// Color theme for the main arch-crowned card across Levels 2, 3, and 5.
enum LevelCardTheme {
  cyan,
  emerald,
  gold,
}

/// Paints the glowing glassmorphism frame and inner pointed arch
/// backdrop for the main arch-crowned card (`assets/2.png` cyan,
/// `assets/3.png` emerald, `assets/5.png` gold, or a custom level [accentColor]).
class Level2ArchCardPainter extends CustomPainter {
  const Level2ArchCardPainter({
    required this.archRise,
    this.theme = LevelCardTheme.cyan,
    this.accentColor,
  });

  final double archRise;
  final LevelCardTheme theme;
  final Color? accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = buildLevel2MainArchPath(size, archRise: archRise);

    final custom = accentColor;
    final fillColors = custom != null
        ? [
            Color.lerp(const Color(0xFF0A1438), custom, 0.24)!
                .withValues(alpha: 0.85),
            const Color(0xD0131245),
            const Color(0xD8140A32),
          ]
        : switch (theme) {
            LevelCardTheme.cyan => const [
                Color(0xD80A235C),
                Color(0xD013154E),
                Color(0xD8150D42),
              ],
            LevelCardTheme.emerald => const [
                Color(0xD80A3640),
                Color(0xD0111946),
                Color(0xD8130E3C),
              ],
            LevelCardTheme.gold => const [
                Color(0xD847232E),
                Color(0xD025103F),
                Color(0xD8140A32),
              ],
          };

    // 1. Frosted deep cosmic glass interior.
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, 0),
          Offset(w * 0.5, h),
          fillColors,
          const [0.0, 0.35, 1.0],
        ),
    );

    // 2. Subtle inner pointed Islamic arch backdrop behind the header.
    final cx = w * 0.5;
    final innerArchW = w * 0.34;
    final innerArchTop = archRise * 0.32;
    final innerArchBase = archRise + 106.0;
    final innerArch = Path()
      ..moveTo(cx - innerArchW, innerArchBase)
      ..lineTo(cx - innerArchW, archRise + 36)
      ..cubicTo(
        cx - innerArchW * 0.94,
        archRise * 0.85,
        cx - innerArchW * 0.42,
        innerArchTop + 18,
        cx,
        innerArchTop,
      )
      ..cubicTo(
        cx + innerArchW * 0.42,
        innerArchTop + 18,
        cx + innerArchW * 0.94,
        archRise * 0.85,
        cx + innerArchW,
        archRise + 36,
      )
      ..lineTo(cx + innerArchW, innerArchBase)
      ..close();

    final innerFillColors = custom != null
        ? [
            custom.withValues(alpha: 0.32),
            custom.withValues(alpha: 0.16),
            custom.withValues(alpha: 0.0),
          ]
        : switch (theme) {
            LevelCardTheme.cyan => const [
                Color(0x7014519E),
                Color(0x45112E74),
                Color(0x00112255),
              ],
            LevelCardTheme.emerald => const [
                Color(0x70125E4C),
                Color(0x450E3D36),
                Color(0x00112255),
              ],
            LevelCardTheme.gold => const [
                Color(0x70784214),
                Color(0x454D2616),
                Color(0x00221030),
              ],
          };
    final innerStrokeColors = custom != null
        ? [
            Color.lerp(custom, Colors.white, 0.40)!.withValues(alpha: 0.45),
            custom.withValues(alpha: 0.22),
            custom.withValues(alpha: 0.0),
          ]
        : switch (theme) {
            LevelCardTheme.cyan => const [
                Color(0x666CD6FF),
                Color(0x334CA6EE),
                Color(0x004CA6EE),
              ],
            LevelCardTheme.emerald => const [
                Color(0x667AFFA8),
                Color(0x334CE88A),
                Color(0x004CA6EE),
              ],
            LevelCardTheme.gold => const [
                Color(0x66FFD26B),
                Color(0x33F29C2E),
                Color(0x00E27814),
              ],
          };

    canvas.drawPath(
      innerArch,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx, innerArchTop),
          Offset(cx, innerArchBase),
          innerFillColors,
          const [0.0, 0.55, 1.0],
        ),
    );
    canvas.drawPath(
      innerArch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..shader = ui.Gradient.linear(
          Offset(cx, innerArchTop),
          Offset(cx, innerArchBase),
          innerStrokeColors,
          const [0.0, 0.65, 1.0],
        ),
    );

    // 3. Outer neon bloom around the card border.
    final bloomColor = custom != null
        ? custom.withValues(alpha: 0.50)
        : switch (theme) {
            LevelCardTheme.cyan => const Color(0x8029B6FF),
            LevelCardTheme.emerald => const Color(0x8026EE68),
            LevelCardTheme.gold => const Color(0x88FF9E24),
          };
    final rimColors = custom != null
        ? [
            Color.lerp(custom, Colors.white, 0.55)!,
            custom,
            Color.lerp(custom, Colors.white, 0.35)!,
          ]
        : switch (theme) {
            LevelCardTheme.cyan => const [
                Color(0xFF9DF0FF),
                Color(0xFF42C4FF),
                Color(0xFF7CE2FF),
              ],
            LevelCardTheme.emerald => const [
                Color(0xFFA8FFC4),
                Color(0xFF39F072),
                Color(0xFF7EFFAA),
              ],
            LevelCardTheme.gold => const [
                Color(0xFFFFF0A8),
                Color(0xFFFFB238),
                Color(0xFFFFD878),
              ],
          };

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0)
        ..color = bloomColor,
    );

    // 4. Crisp luminous rim.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, 0),
          Offset(w * 0.5, h),
          rimColors,
          const [0.0, 0.50, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant Level2ArchCardPainter oldDelegate) =>
      oldDelegate.archRise != archRise ||
      oldDelegate.theme != theme ||
      oldDelegate.accentColor != accentColor;
}

/// Paints each Islamic pointed-arch prayer tile inside "Current Tasks".
class PrayerArchTilePainter extends CustomPainter {
  const PrayerArchTilePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = math.min(11.0, w * 0.16);
    final shoulderY = h * 0.16;

    final path = Path()
      ..moveTo(0, shoulderY)
      ..quadraticBezierTo(w * 0.06, h * 0.06, w * 0.28, h * 0.04)
      ..quadraticBezierTo(w * 0.44, h * 0.025, w * 0.50, 0)
      ..quadraticBezierTo(w * 0.56, h * 0.025, w * 0.72, h * 0.04)
      ..quadraticBezierTo(w * 0.94, h * 0.06, w, shoulderY)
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
            Color(0x90152B6E),
            Color(0xAA10174B),
          ],
        ),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0)
        ..color = const Color(0x5542C4FF),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, 0),
          Offset(w * 0.5, h),
          const [
            Color(0xEE8CE8FF),
            Color(0xAA4BB8FF),
            Color(0x665B88E0),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant PrayerArchTilePainter oldDelegate) => false;
}

/// Paints the glowing golden 5-point star icon beside "New Task".
class GoldStarIconPainter extends CustomPainter {
  const GoldStarIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final outerR = size.width * 0.46;
    final innerR = outerR * 0.44;

    canvas.drawCircle(
      c,
      outerR * 1.15,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
        ..color = const Color(0x88FFC130),
    );

    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.radial(
          c + Offset(-outerR * 0.15, -outerR * 0.2),
          outerR * 1.2,
          const [
            Color(0xFFFFFCE0),
            Color(0xFFFFCF48),
            Color(0xFFE68A12),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant GoldStarIconPainter oldDelegate) => false;
}

/// Paints the tapering golden line with center 4-point star beneath "Tahajjud".
class TahajjudDividerPainter extends CustomPainter {
  const TahajjudDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cy = size.height * 0.5;

    canvas.drawLine(
      Offset(0, cy),
      Offset(w, cy),
      Paint()
        ..strokeWidth = 1.2
        ..shader = ui.Gradient.linear(
          Offset(0, cy),
          Offset(w, cy),
          const [
            Color(0x00FFD27D),
            Color(0xCCFFE094),
            Color(0xCCFFE094),
            Color(0x00FFD27D),
          ],
          const [0.0, 0.35, 0.65, 1.0],
        ),
    );

    final sr = size.height * 0.44;
    final cw = sr * 0.24;
    final cx = w * 0.5;
    final star = Path()
      ..moveTo(cx, cy - sr)
      ..quadraticBezierTo(cx + cw, cy - cw, cx + sr, cy)
      ..quadraticBezierTo(cx + cw, cy + cw, cx, cy + sr)
      ..quadraticBezierTo(cx - cw, cy + cw, cx - sr, cy)
      ..quadraticBezierTo(cx - cw, cy - cw, cx, cy - sr)
      ..close();

    canvas.drawCircle(
      Offset(cx, cy),
      sr * 1.1,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0x99FFD260),
    );
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFF2B8));
  }

  @override
  bool shouldRepaint(covariant TahajjudDividerPainter oldDelegate) => false;
}

/// Shared painter helper for the glowing golden filigree crescent moon with
/// purple base clouds used in Level 2 and Level 3 Tahajjud illustrations.
void paintGoldenFiligreeCrescent(
  Canvas canvas, {
  required Offset moonCenter,
  required double r,
  required double breath,
  Color secondaryAura = const Color(0x55B84AE8),
}) {
  // Warm golden ambient aura behind crescent.
  canvas.drawCircle(
    moonCenter,
    r * (1.85 + 0.08 * breath),
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(
        moonCenter,
        r * (1.85 + 0.08 * breath),
        [
          Color.fromARGB((135 + 24 * breath).round(), 255, 195, 75),
          secondaryAura,
          const Color(0x00000000),
        ],
        const [0.0, 0.50, 1.0],
      ),
  );

  final outer = Path()..addOval(Rect.fromCircle(center: moonCenter, radius: r));
  final inner = Path()
    ..addOval(
      Rect.fromCircle(
        center: moonCenter + Offset(r * 0.38, -r * 0.20),
        radius: r * 0.80,
      ),
    );
  final crescent = Path.combine(PathOperation.difference, outer, inner);

  // Outer golden glow around crescent.
  canvas.drawPath(
    crescent,
    Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
      ..color = const Color(0xBBFFC854),
  );

  // Golden crescent fill.
  canvas.drawPath(
    crescent,
    Paint()
      ..shader = ui.Gradient.radial(
        moonCenter + Offset(-r * 0.25, r * 0.18),
        r * 1.45,
        const [
          Color(0xFFFFFCE2),
          Color(0xFFFFD564),
          Color(0xFFE88D1E),
        ],
        const [0.0, 0.55, 1.0],
      ),
  );

  // Intricate filigree arabesque lattice clipped inside the golden crescent.
  canvas.save();
  canvas.clipPath(crescent);
  final filigreePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..color = const Color(0x88FFF6C8);
  final filigreeShadow = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.3
    ..color = const Color(0x55B85A0A);

  for (var i = -3; i <= 3; i++) {
    final ringCenter = moonCenter + Offset(-r * 0.34, i * r * 0.28);
    canvas.drawCircle(ringCenter, r * 0.22, filigreeShadow);
    canvas.drawCircle(ringCenter, r * 0.21, filigreePaint);
  }
  canvas.restore();

  // Crisp luminous rim on the crescent.
  canvas.drawPath(
    crescent,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFFFFF7D2),
  );
}

/// Paints the Tahajjud inner card cosmic clouds, twinkling stars, and large
/// glowing golden filigree crescent moon matching `assets/2.png`.
class TahajjudCrescentCardPainter extends CustomPainter {
  TahajjudCrescentCardPainter({
    required Animation<double> ambientAnimation,
    required this.isCompleted,
  })  : _ambientAnimation = ambientAnimation,
        super(repaint: ambientAnimation);

  final Animation<double> _ambientAnimation;
  final bool isCompleted;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final twoPiT = _ambientAnimation.value * 2.0 * math.pi;
    final breath = 0.5 + 0.5 * math.sin(twoPiT * 2.0);

    // Subtle cosmic stars on the left side behind the moon.
    final starPaint = Paint()..color = const Color(0xCCFFE8B8);
    for (final s in const [
      (0.11, 0.22, 1.1),
      (0.17, 0.14, 0.9),
      (0.32, 0.20, 1.2),
      (0.36, 0.42, 1.0),
      (0.42, 0.30, 1.4),
      (0.08, 0.58, 1.0),
    ]) {
      canvas.drawCircle(Offset(w * s.$1, h * s.$2), s.$3, starPaint);
    }
    _drawMiniSparkle(canvas, Offset(w * 0.41, h * 0.28), 5.0);
    _drawMiniSparkle(canvas, Offset(w * 0.10, h * 0.30), 3.8);

    // Crescent center & radius in left half of the inner card.
    paintGoldenFiligreeCrescent(
      canvas,
      moonCenter: Offset(w * 0.245, h * 0.46),
      r: math.min(w * 0.165, h * 0.38),
      breath: breath,
      secondaryAura:
          isCompleted ? const Color(0x331FE864) : const Color(0x55B84AE8),
    );

    // Soft purple clouds along the bottom-left beneath the crescent moon.
    final cloudBaseY = h * 0.92;
    for (final c in const [
      (0.06, 0.92, 0.10),
      (0.14, 0.94, 0.11),
      (0.24, 0.92, 0.12),
      (0.35, 0.95, 0.11),
      (0.45, 0.97, 0.09),
    ]) {
      final center = Offset(w * c.$1, h * c.$2);
      final cr = w * c.$3;
      canvas.drawCircle(
        center,
        cr,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, cr * 0.20)
          ..shader = ui.Gradient.radial(
            center + Offset(0, -cr * 0.30),
            cr * 1.1,
            const [
              Color(0xCCA855F7),
              Color(0xCC5B1DA6),
              Color(0xE0250B56),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }
    // Slight dark wash at bottom-left edge so clouds blend softly.
    canvas.drawRect(
      Rect.fromLTRB(0, cloudBaseY - 4, w * 0.55, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, cloudBaseY - 4),
          Offset(0, h),
          const [Color(0x00150A3E), Color(0x66150A3E)],
        ),
    );
  }

  void _drawMiniSparkle(Canvas canvas, Offset center, double r) {
    final cw = r * 0.22;
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx + cw, center.dy - cw, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx + cw, center.dy + cw, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx - cw, center.dy + cw, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx - cw, center.dy - cw, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFF0B8));
  }

  @override
  bool shouldRepaint(covariant TahajjudCrescentCardPainter oldDelegate) =>
      oldDelegate.isCompleted != isCompleted;
}
