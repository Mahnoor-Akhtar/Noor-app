import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/auth_form_data.dart';

/// Paints the static deep purple night sky, optional prominent top scalloped
/// Islamic arch, detailed mosque silhouette with warm glowing windows,
/// and the two hanging brass Ramadan lanterns suspended by chains.
class CosmicEnvironmentPainter extends CustomPainter {
  const CosmicEnvironmentPainter({required this.variant});

  final CosmicAuthVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final orbCenter = Offset(w * 0.5, h * 0.162);

    // 1. Deep cosmic night-sky gradient.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          orbCenter,
          size.longestSide * 0.78,
          const [
            Color(0xFF2B075D),
            Color(0xFF17033B),
            Color(0xFF0C0123),
            Color(0xFF060015),
          ],
          const [0.0, 0.30, 0.65, 1.0],
        ),
    );

    // Subtle diagonal cosmic nebula streaks behind the lanterns & mosque.
    _paintNebulaWash(canvas, size);

    // 2. Decorative scalloped Islamic arch at the top (prominent on Sign In).
    _paintTopIslamicArch(
      canvas,
      size,
      prominent: variant == CosmicAuthVariant.signIn,
    );

    // 3. Central horizon bloom behind the mosque portal.
    final portalGlowCenter = Offset(w * 0.5, h * 0.342);
    canvas.drawCircle(
      portalGlowCenter,
      w * 0.24,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          portalGlowCenter,
          w * 0.24,
          const [
            Color(0xB8F598FF),
            Color(0x66A128F0),
            Color(0x00400480),
          ],
          const [0.0, 0.38, 1.0],
        ),
    );

    // 4. Grand Islamic mosque silhouette with domes, minarets & warm windows.
    _paintMosqueSilhouette(canvas, size, orbCenter);

    // 5. Two detailed hanging Islamic lanterns at upper-left & upper-right.
    _paintHangingLantern(canvas, size, cx: w * 0.105, isLeft: true);
    _paintHangingLantern(canvas, size, cx: w * 0.895, isLeft: false);
  }

  void _paintNebulaWash(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final streakPath = Path()
      ..moveTo(w * 0.15, h * 0.24)
      ..lineTo(w * 0.92, -h * 0.02)
      ..lineTo(w * 1.05, h * 0.08)
      ..lineTo(w * 0.28, h * 0.34)
      ..close();

    canvas.drawPath(
      streakPath,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.07)
        ..shader = ui.Gradient.linear(
          Offset(w * 0.2, h * 0.3),
          Offset(w * 0.95, 0),
          const [
            Color(0x00521299),
            Color(0x308F2DF2),
            Color(0x186314B5),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );
  }

  void _paintTopIslamicArch(
    Canvas canvas,
    Size size, {
    required bool prominent,
  }) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final hw = math.min(w * 0.44, h * 0.32);

    double lx(double t) => cx - hw * t;
    double rx(double t) => cx + hw * t;
    double py(double yFrac) => h * yFrac;

    final archPath = Path()
      ..moveTo(lx(1.02), py(0.205))
      ..lineTo(lx(1.02), py(0.145))
      ..cubicTo(lx(1.00), py(0.102), lx(0.86), py(0.082), lx(0.72), py(0.092))
      ..cubicTo(lx(0.70), py(0.052), lx(0.54), py(0.028), lx(0.37), py(0.038))
      ..cubicTo(lx(0.34), py(0.004), lx(0.18), py(-0.015), cx, py(-0.020))
      ..cubicTo(rx(0.18), py(-0.015), rx(0.34), py(0.004), rx(0.37), py(0.038))
      ..cubicTo(rx(0.54), py(0.028), rx(0.70), py(0.052), rx(0.72), py(0.092))
      ..cubicTo(rx(0.86), py(0.082), rx(1.00), py(0.102), rx(1.02), py(0.145))
      ..lineTo(rx(1.02), py(0.205));

    final glowAlpha = prominent ? 0.55 : 0.22;
    final lineAlpha = prominent ? 0.85 : 0.35;

    canvas.drawPath(
      archPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = prominent ? 4.5 : 3.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5)
        ..shader = ui.Gradient.linear(
          Offset(cx, 0),
          Offset(cx, py(0.205)),
          [
            const Color(0xFFE69EFF).withValues(alpha: glowAlpha),
            const Color(0xFF9E38E8).withValues(alpha: glowAlpha * 0.45),
            const Color(0x0040087A),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    canvas.drawPath(
      archPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = prominent ? 1.45 : 0.95
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          Offset(cx, 0),
          Offset(cx, py(0.205)),
          [
            const Color(0xFFF6C8FF).withValues(alpha: lineAlpha),
            const Color(0xFFA94CE8).withValues(alpha: lineAlpha * 0.55),
            const Color(0x0040087A),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  void _paintMosqueSilhouette(
    Canvas canvas,
    Size size,
    Offset orbCenter,
  ) {
    final w = size.width;
    final h = size.height;
    final baseLineY = h * 0.365;

    final silhouettePath = Path()..moveTo(w * 0.14, baseLineY);

    // Build symmetrical mosque roofline from left to right.
    silhouettePath.lineTo(w * 0.16, h * 0.326);
    _addDome(silhouettePath, cx: w * 0.195, baseY: h * 0.326, width: w * 0.045, height: h * 0.022);
    _addMinaret(silhouettePath, cx: w * 0.220, baseY: h * 0.326, width: w * 0.015, topY: h * 0.244);
    silhouettePath.lineTo(w * 0.252, h * 0.322);
    _addMinaret(silhouettePath, cx: w * 0.268, baseY: h * 0.322, width: w * 0.020, topY: h * 0.202);
    _addDome(silhouettePath, cx: w * 0.305, baseY: h * 0.322, width: w * 0.044, height: h * 0.024);
    _addMinaret(silhouettePath, cx: w * 0.334, baseY: h * 0.322, width: w * 0.014, topY: h * 0.252);
    _addDome(silhouettePath, cx: w * 0.372, baseY: h * 0.316, width: w * 0.068, height: h * 0.040);
    _addDome(silhouettePath, cx: w * 0.432, baseY: h * 0.314, width: w * 0.048, height: h * 0.028);

    // Central grand dome directly beneath the Noor orb.
    _addDome(silhouettePath, cx: w * 0.500, baseY: h * 0.310, width: w * 0.090, height: h * 0.056);

    // Symmetrical right wing.
    _addDome(silhouettePath, cx: w * 0.568, baseY: h * 0.314, width: w * 0.048, height: h * 0.028);
    _addDome(silhouettePath, cx: w * 0.628, baseY: h * 0.316, width: w * 0.068, height: h * 0.040);
    _addMinaret(silhouettePath, cx: w * 0.666, baseY: h * 0.322, width: w * 0.014, topY: h * 0.252);
    _addDome(silhouettePath, cx: w * 0.695, baseY: h * 0.322, width: w * 0.044, height: h * 0.024);
    _addMinaret(silhouettePath, cx: w * 0.732, baseY: h * 0.322, width: w * 0.020, topY: h * 0.202);
    silhouettePath.lineTo(w * 0.748, h * 0.322);
    _addMinaret(silhouettePath, cx: w * 0.780, baseY: h * 0.326, width: w * 0.015, topY: h * 0.244);
    _addDome(silhouettePath, cx: w * 0.805, baseY: h * 0.326, width: w * 0.045, height: h * 0.022);
    silhouettePath.lineTo(w * 0.86, baseLineY);
    silhouettePath.close();

    // Dark cosmic purple mosque body.
    canvas.drawPath(
      silhouettePath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, h * 0.20),
          Offset(w * 0.5, baseLineY),
          const [
            Color(0xFF1A053A),
            Color(0xFF100228),
            Color(0xFF0A011B),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Subtle glowing lavender rim backlight from the orb behind the domes.
    canvas.drawPath(
      silhouettePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..shader = ui.Gradient.radial(
          orbCenter + Offset(0, h * 0.05),
          w * 0.38,
          const [
            Color(0x88D084FF),
            Color(0x387822C4),
            Color(0x00180438),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Warm glowing arched mosque windows.
    _paintMosqueWindows(canvas, size);
  }

  void _addDome(
    Path path, {
    required double cx,
    required double baseY,
    required double width,
    required double height,
  }) {
    final hw = width * 0.5;
    final tipY = baseY - height;
    path
      ..lineTo(cx - hw, baseY)
      ..cubicTo(
        cx - hw * 1.08,
        baseY - height * 0.45,
        cx - hw * 0.52,
        baseY - height * 0.82,
        cx,
        tipY,
      )
      ..lineTo(cx, tipY - height * 0.22)
      ..lineTo(cx, tipY)
      ..cubicTo(
        cx + hw * 0.52,
        baseY - height * 0.82,
        cx + hw * 1.08,
        baseY - height * 0.45,
        cx + hw,
        baseY,
      );
  }

  void _addMinaret(
    Path path, {
    required double cx,
    required double baseY,
    required double width,
    required double topY,
  }) {
    final hw = width * 0.5;
    final balconyY1 = ui.lerpDouble(baseY, topY, 0.42)!;
    final balconyY2 = ui.lerpDouble(baseY, topY, 0.72)!;
    final capBaseY = ui.lerpDouble(baseY, topY, 0.82)!;

    path
      ..lineTo(cx - hw, baseY)
      ..lineTo(cx - hw * 0.92, balconyY1)
      ..lineTo(cx - hw * 1.32, balconyY1)
      ..lineTo(cx - hw * 1.32, balconyY1 - 2.5)
      ..lineTo(cx - hw * 0.86, balconyY1 - 2.5)
      ..lineTo(cx - hw * 0.78, balconyY2)
      ..lineTo(cx - hw * 1.18, balconyY2)
      ..lineTo(cx - hw * 1.18, balconyY2 - 2.2)
      ..lineTo(cx - hw * 0.72, balconyY2 - 2.2)
      ..lineTo(cx - hw * 0.68, capBaseY)
      ..quadraticBezierTo(cx - hw * 0.8, capBaseY - 4, cx, topY)
      ..lineTo(cx, topY - 6)
      ..lineTo(cx, topY)
      ..quadraticBezierTo(cx + hw * 0.8, capBaseY - 4, cx + hw * 0.68, capBaseY)
      ..lineTo(cx + hw * 0.72, balconyY2 - 2.2)
      ..lineTo(cx + hw * 1.18, balconyY2 - 2.2)
      ..lineTo(cx + hw * 1.18, balconyY2)
      ..lineTo(cx + hw * 0.78, balconyY2)
      ..lineTo(cx + hw * 0.86, balconyY1 - 2.5)
      ..lineTo(cx + hw * 1.32, balconyY1 - 2.5)
      ..lineTo(cx + hw * 1.32, balconyY1)
      ..lineTo(cx + hw * 0.92, balconyY1)
      ..lineTo(cx + hw, baseY);
  }

  void _paintMosqueWindows(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final haloPaint = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0)
      ..color = const Color(0x88FF9E44);

    // Helper to draw a pointed arched warm glowing window.
    void drawWindow(double nx, double ny, double winW, double winH) {
      final cx = w * nx;
      final bottom = h * ny;
      final top = bottom - winH;
      final hw = winW * 0.5;

      final winPath = Path()
        ..moveTo(cx - hw, bottom)
        ..lineTo(cx - hw, top + winH * 0.42)
        ..quadraticBezierTo(cx - hw * 0.7, top + 1.5, cx, top)
        ..quadraticBezierTo(cx + hw * 0.7, top + 1.5, cx + hw, top + winH * 0.42)
        ..lineTo(cx + hw, bottom)
        ..close();

      canvas.drawPath(winPath, haloPaint);
      canvas.drawPath(
        winPath,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx, top),
            Offset(cx, bottom),
            const [
              Color(0xFFFFF6CC),
              Color(0xFFFFC166),
              Color(0xFFE86E34),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }

    // Main arched facade windows underneath central & side domes.
    const clusters = [
      (0.356, 0.340, 0.0085, 0.015),
      (0.372, 0.340, 0.0105, 0.018),
      (0.388, 0.340, 0.0085, 0.015),
      (0.424, 0.340, 0.0075, 0.014),
      (0.438, 0.340, 0.0075, 0.014),
      (0.480, 0.342, 0.0085, 0.015),
      (0.500, 0.342, 0.0125, 0.020),
      (0.520, 0.342, 0.0085, 0.015),
      (0.562, 0.340, 0.0075, 0.014),
      (0.576, 0.340, 0.0075, 0.014),
      (0.612, 0.340, 0.0085, 0.015),
      (0.628, 0.340, 0.0105, 0.018),
      (0.644, 0.340, 0.0085, 0.015),
    ];
    for (final c in clusters) {
      drawWindow(c.$1, c.$2, w * c.$3, h * c.$4);
    }

    // Small glowing upper windows along outer wing & minarets.
    const smallWindows = [
      (0.186, 0.339),
      (0.195, 0.339),
      (0.204, 0.339),
      (0.268, 0.258),
      (0.268, 0.296),
      (0.305, 0.339),
      (0.695, 0.339),
      (0.732, 0.258),
      (0.732, 0.296),
      (0.796, 0.339),
      (0.805, 0.339),
      (0.814, 0.339),
    ];
    for (final s in smallWindows) {
      drawWindow(s.$1, s.$2, w * 0.0055, h * 0.010);
    }
  }

  void _paintHangingLantern(
    Canvas canvas,
    Size size, {
    required double cx,
    required bool isLeft,
  }) {
    final w = size.width;
    final h = size.height;
    final bodyW = w * 0.092;
    final topRingY = h * 0.044;
    final domeTopY = h * 0.052;
    final glassTopY = h * 0.086;
    final glassBottomY = h * 0.148;
    final finialBottomY = h * 0.174;
    final glowCenter = Offset(cx, (glassTopY + glassBottomY) * 0.5);

    // 1. Warm amber-peach ambient aura radiating around the lantern.
    canvas.drawCircle(
      glowCenter,
      w * 0.135,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          glowCenter,
          w * 0.135,
          const [
            Color(0x99FFBE72),
            Color(0x44E8704A),
            Color(0x00400860),
          ],
          const [0.0, 0.42, 1.0],
        ),
    );

    // 2. Suspension chain from top edge down to lantern ring.
    final chainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFFD89F8A);
    for (var y = 0.0; y < topRingY - 3; y += 5.5) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, y + 2.5), width: 3.0, height: 5.0),
        chainPaint,
      );
    }
    canvas.drawCircle(
      Offset(cx, topRingY),
      3.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFF3BF99),
    );

    // 3. Ornate dome cupola cap.
    final domePath = Path()
      ..moveTo(cx - bodyW * 0.52, glassTopY)
      ..cubicTo(
        cx - bodyW * 0.52,
        glassTopY - (glassTopY - domeTopY) * 0.55,
        cx - bodyW * 0.16,
        domeTopY + 3,
        cx,
        domeTopY - 4,
      )
      ..cubicTo(
        cx + bodyW * 0.16,
        domeTopY + 3,
        cx + bodyW * 0.52,
        glassTopY - (glassTopY - domeTopY) * 0.55,
        cx + bodyW * 0.52,
        glassTopY,
      )
      ..close();

    canvas.drawPath(
      domePath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx - bodyW * 0.5, domeTopY),
          Offset(cx + bodyW * 0.5, glassTopY),
          [
            isLeft ? const Color(0xFF8C4C6A) : const Color(0xFFE09F83),
            const Color(0xFFBC747A),
            isLeft ? const Color(0xFFE09F83) : const Color(0xFF7D3C5E),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // Decorative collar rim between dome and glass cage.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          cx - bodyW * 0.55,
          glassTopY - 3,
          cx + bodyW * 0.55,
          glassTopY + 2,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFD58F84),
    );

    // 4. Faceted glowing glass lantern body.
    final glassRect = Rect.fromLTRB(
      cx - bodyW * 0.48,
      glassTopY + 2,
      cx + bodyW * 0.48,
      glassBottomY,
    );
    final glassPath = Path()
      ..moveTo(glassRect.left, glassRect.top)
      ..lineTo(glassRect.right, glassRect.top)
      ..lineTo(cx + bodyW * 0.42, glassBottomY)
      ..lineTo(cx - bodyW * 0.42, glassBottomY)
      ..close();

    canvas.drawPath(
      glassPath,
      Paint()
        ..shader = ui.Gradient.radial(
          glowCenter,
          bodyW * 0.65,
          const [
            Color(0xFFFFFDF0),
            Color(0xFFFFD885),
            Color(0xFFF39356),
            Color(0xFF9C425E),
          ],
          const [0.0, 0.32, 0.68, 1.0],
        ),
    );

    // Ornate arched brass mullions & lattice panes over the glowing glass.
    final framePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45
      ..color = const Color(0xFF5D264A);
    canvas.drawPath(glassPath, framePaint);

    for (final frac in [-0.20, 0.20]) {
      final mx = cx + bodyW * frac;
      canvas.drawLine(
        Offset(mx, glassTopY + 2),
        Offset(mx * 0.996 + cx * 0.004, glassBottomY),
        framePaint,
      );
    }

    // Subtle arched window cutouts inside the panes.
    for (final offsetFrac in [-0.30, 0.0, 0.30]) {
      final px = cx + bodyW * offsetFrac;
      final archW = bodyW * 0.16;
      final archTop = glassTopY + 7;
      final paneArch = Path()
        ..moveTo(px - archW * 0.5, glassBottomY - 3)
        ..lineTo(px - archW * 0.5, archTop + 8)
        ..quadraticBezierTo(px, archTop, px + archW * 0.5, archTop + 8)
        ..lineTo(px + archW * 0.5, glassBottomY - 3);
      canvas.drawPath(
        paneArch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = const Color(0xAA6A2C4F),
      );
    }

    // 5. Tapered brass base & hanging finial drop.
    final basePath = Path()
      ..moveTo(cx - bodyW * 0.45, glassBottomY)
      ..lineTo(cx + bodyW * 0.45, glassBottomY)
      ..lineTo(cx + bodyW * 0.12, glassBottomY + (finialBottomY - glassBottomY) * 0.55)
      ..lineTo(cx, finialBottomY)
      ..lineTo(cx - bodyW * 0.12, glassBottomY + (finialBottomY - glassBottomY) * 0.55)
      ..close();

    canvas.drawPath(
      basePath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx - bodyW * 0.4, glassBottomY),
          Offset(cx + bodyW * 0.4, finialBottomY),
          const [
            Color(0xFF7D3B5B),
            Color(0xFFD59283),
            Color(0xFF5D264A),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant CosmicEnvironmentPainter oldDelegate) =>
      oldDelegate.variant != variant;
}
