import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Interactive progression node on the Noor Level Map.
///
/// When [isActive] is true (Level 1 by default), renders the vivid glowing
/// purple active orb with pulsing aura, bold white level number, and dark
/// purple rounded pill badge beneath it. Locked levels render as translucent
/// cosmic glass orbs with a crisp padlock icon.
class LevelNodeWidget extends StatelessWidget {
  const LevelNodeWidget({
    super.key,
    required this.level,
    required this.radius,
    required this.isActive,
    required this.pulseAnimation,
    this.onTap,
  });

  final int level;
  final double radius;
  final bool isActive;
  final Animation<double> pulseAnimation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final orbDiameter = radius * 2.0;
    final labelFontSize = (radius * 0.36).clamp(11.5, 16.5);
    final labelPadH = (radius * 0.36).clamp(12.0, 20.0);
    final labelPadV = (radius * 0.11).clamp(3.5, 6.0);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: orbDiameter * 1.45,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: orbDiameter,
              height: orbDiameter,
              child: CustomPaint(
                painter: _LevelOrbPainter(
                  isActive: isActive,
                  pulseAnimation: pulseAnimation,
                ),
                child: Center(
                  child: isActive
                      ? Text(
                          '$level',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: (radius * 0.92).clamp(24.0, 44.0),
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                            shadows: const [
                              Shadow(
                                color: Color(0xAAFFFFFF),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        )
                      : Icon(
                          Icons.lock,
                          color: const Color(0xEFE8DAFF),
                          size: (radius * 0.62).clamp(18.0, 28.0),
                        ),
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(0, -radius * 0.20),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: labelPadH,
                  vertical: labelPadV,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xEB1D073E),
                  border: Border.all(
                    color: isActive
                        ? const Color(0xCCE6A8FF)
                        : const Color(0x66B46EFF),
                    width: isActive ? 1.25 : 0.95,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isActive
                          ? const Color(0x999B2EFF)
                          : const Color(0x552E095A),
                      blurRadius: isActive ? 14 : 8,
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Level $level',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: labelFontSize,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelOrbPainter extends CustomPainter {
  _LevelOrbPainter({
    required this.isActive,
    required Animation<double> pulseAnimation,
  })  : _pulseAnimation = pulseAnimation,
        super(repaint: isActive ? pulseAnimation : null);

  final bool isActive;
  final Animation<double> _pulseAnimation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final r = size.width * 0.5;

    if (isActive) {
      final phase = _pulseAnimation.value * 2.0 * math.pi * 2.0;
      final pulse = 0.5 + 0.5 * math.sin(phase);

      // Strong pulsing purple outer aura around active Level 1.
      canvas.drawCircle(
        center,
        r * (1.58 + 0.08 * pulse),
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(
            center,
            r * (1.58 + 0.08 * pulse),
            [
              Color.fromARGB((185 + 40 * pulse).round(), 184, 52, 255),
              Color.fromARGB((105 + 25 * pulse).round(), 132, 16, 224),
              const Color(0x003B0478),
            ],
            const [0.46, 0.72, 1.0],
          ),
      );

      // Vivid glowing purple glass sphere interior.
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            center - Offset(r * 0.12, r * 0.15),
            r * 1.1,
            const [
              Color(0xFF9F32FF),
              Color(0xFF6B0FD6),
              Color(0xFF470699),
              Color(0xFFCC68FF),
            ],
            const [0.0, 0.45, 0.80, 1.0],
          ),
      );
    } else {
      // Subtle ambient rim shadow/glow behind locked glass node.
      canvas.drawCircle(
        center,
        r * 1.24,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(
            center,
            r * 1.24,
            const [
              Color(0x55983BF0),
              Color(0x224D128C),
              Color(0x00000000),
            ],
            const [0.55, 0.80, 1.0],
          ),
      );

      // Translucent dark cosmic glass body for locked levels.
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            center + Offset(r * 0.14, r * 0.16),
            r * 1.05,
            const [
              Color(0xF5150434),
              Color(0xEE290C58),
              Color(0xEA5B279C),
              Color(0xF29F58DE),
            ],
            const [0.0, 0.56, 0.86, 1.0],
          ),
      );
    }

    // Top-left frosted glass specular crescent highlight.
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: r)),
    );
    canvas.drawCircle(
      center - Offset(r * 0.42, r * 0.45),
      r * 0.72,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          center - Offset(r * 0.42, r * 0.45),
          r * 0.72,
          [
            Color.fromARGB(isActive ? 130 : 92, 255, 240, 255),
            const Color(0x00B866FF),
          ],
        ),
    );
    canvas.restore();

    // Crisp luminous outer glass rim.
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? 2.4 : 1.5
        ..shader = ui.Gradient.sweep(
          center,
          isActive
              ? const [
                  Color(0xFFE088FF),
                  Color(0xFFFFFFFF),
                  Color(0xFFBA55FF),
                  Color(0xFFFFFFFF),
                  Color(0xFFE088FF),
                ]
              : const [
                  Color(0x999B58D8),
                  Color(0xEEFFFFFF),
                  Color(0x66722EB8),
                  Color(0xCCDFB4FF),
                  Color(0x999B58D8),
                ],
          const [0.0, 0.25, 0.50, 0.75, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _LevelOrbPainter oldDelegate) =>
      oldDelegate.isActive != isActive;
}
