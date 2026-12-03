import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Top HUD bar for the Noor Level Map:
/// - Top-left: circular glowing glass Settings button.
/// - Top-right: glowing star points pill (`125`) + circular user avatar.
class LevelHudBar extends StatelessWidget {
  const LevelHudBar({
    super.key,
    this.points = 125,
    this.onProfileTap,
    this.onPointsTap,
    this.onSettingsTap,
  });

  final int points;
  final VoidCallback? onProfileTap;
  final VoidCallback? onPointsTap;
  final VoidCallback? onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          _GlassHudPill(
            key: const Key('hud_settings_button'),
            onTap: onSettingsTap,
            isCircle: true,
            padding: const EdgeInsets.all(10),
            child: const Icon(
              Icons.settings,
              color: Colors.white,
              size: 21,
            ),
          ),
          const Spacer(),
          _GlassHudPill(
            onTap: onPointsTap,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CustomPaint(painter: _GoldStarPainter()),
                ),
                const SizedBox(width: 7),
                Text(
                  '$points',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _CircularAvatarButton(
            key: const Key('hud_profile_avatar'),
            onTap: onProfileTap,
          ),
        ],
      ),
    );
  }
}

class _CircularAvatarButton extends StatelessWidget {
  const _CircularAvatarButton({
    super.key,
    this.onTap,
  });

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xAAE8C8FF),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88992BFF),
            blurRadius: 16,
          ),
        ],
      ),
      child: ClipOval(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap ?? () {},
            customBorder: const CircleBorder(),
            splashColor: const Color(0x33FFFFFF),
            child: const CustomPaint(
              painter: _AvatarPortraitPainter(),
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stylized cosmic portrait avatar so the top-right profile circle renders
/// a crisp illustrated avatar picture without relying on network images.
class _AvatarPortraitPainter extends CustomPainter {
  const _AvatarPortraitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.5);

    // Warm violet-to-twilight cosmic background inside avatar circle.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(w * 0.5, h * 0.35),
          w * 0.65,
          const [
            Color(0xFFD178FF),
            Color(0xFF7D24DB),
            Color(0xFF2B0759),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Subtle stars in avatar backdrop.
    final starPaint = Paint()..color = const Color(0xAAFFF0FF);
    canvas.drawCircle(Offset(w * 0.22, h * 0.24), 1.2, starPaint);
    canvas.drawCircle(Offset(w * 0.78, h * 0.22), 1.4, starPaint);

    // Shoulders / robe.
    final shoulders = Path()
      ..moveTo(w * 0.12, h * 1.05)
      ..quadraticBezierTo(w * 0.22, h * 0.68, w * 0.50, h * 0.68)
      ..quadraticBezierTo(w * 0.78, h * 0.68, w * 0.88, h * 1.05)
      ..close();
    canvas.drawPath(
      shoulders,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.5, h * 0.68),
          Offset(w * 0.5, h),
          const [Color(0xFF531B99), Color(0xFF230748)],
        ),
    );

    // Collar trim.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.37, h * 0.70)
        ..quadraticBezierTo(w * 0.50, h * 0.80, w * 0.63, h * 0.70),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFFFD885),
    );

    // Head & face.
    final headCenter = Offset(center.dx, h * 0.45);
    canvas.drawOval(
      Rect.fromCenter(center: headCenter, width: w * 0.36, height: h * 0.39),
      Paint()
        ..shader = ui.Gradient.radial(
          headCenter - Offset(w * 0.04, h * 0.05),
          w * 0.24,
          const [Color(0xFFFFE0C8), Color(0xFFE5AE8C)],
        ),
    );

    // Hair / cap silhouette.
    final hair = Path()
      ..moveTo(w * 0.31, h * 0.42)
      ..cubicTo(w * 0.30, h * 0.22, w * 0.70, h * 0.22, w * 0.69, h * 0.42)
      ..quadraticBezierTo(w * 0.60, h * 0.31, w * 0.50, h * 0.32)
      ..quadraticBezierTo(w * 0.40, h * 0.31, w * 0.31, h * 0.42)
      ..close();
    canvas.drawPath(hair, Paint()..color = const Color(0xFF1F0A38));

    // Friendly eyes & subtle smile.
    final featurePaint = Paint()..color = const Color(0xFF2D0E4E);
    canvas.drawCircle(Offset(w * 0.43, h * 0.45), 1.4, featurePaint);
    canvas.drawCircle(Offset(w * 0.57, h * 0.45), 1.4, featurePaint);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.51),
        width: w * 0.12,
        height: h * 0.06,
      ),
      0.15,
      2.84,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF9C544B),
    );
  }

  @override
  bool shouldRepaint(covariant _AvatarPortraitPainter oldDelegate) => false;
}

class _GlassHudPill extends StatelessWidget {
  const _GlassHudPill({
    super.key,
    required this.child,
    required this.padding,
    this.onTap,
    this.isCircle = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(isCircle ? 999 : 24);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x668C28F2),
            blurRadius: 16,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap ?? () {},
              borderRadius: radius,
              splashColor: const Color(0x33FFFFFF),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0x7043147A),
                      Color(0x55240848),
                    ],
                  ),
                  border: Border.all(
                    color: const Color(0x70E6C8FF),
                    width: 1.15,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldStarPainter extends CustomPainter {
  const _GoldStarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final outerR = size.width * 0.48;
    final innerR = outerR * 0.44;

    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -1.5707963267948966 + i * 0.6283185307179586;
      final r = i.isEven ? outerR : innerR;
      final x = cx + r * _trigCos(angle);
      final y = cy + r * _trigSin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0x88FFCC40),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx, 0),
          Offset(cx, size.height),
          const [
            Color(0xFFFFF299),
            Color(0xFFFFC938),
            Color(0xFFE68912),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
  }

  static double _trigCos(double x) => _trigSin(x + 1.5707963267948966);

  static double _trigSin(double x) {
    const twoPi = 6.283185307179586;
    var a = x % twoPi;
    if (a > 3.141592653589793) a -= twoPi;
    if (a < -3.141592653589793) a += twoPi;
    final a2 = a * a;
    return a * (1 - a2 / 6 * (1 - a2 / 20 * (1 - a2 / 42)));
  }

  @override
  bool shouldRepaint(covariant _GoldStarPainter oldDelegate) => false;
}
