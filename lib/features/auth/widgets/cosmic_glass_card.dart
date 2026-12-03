import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Frosted purple glassmorphism container matching the exact neon outer glow,
/// gradient rim highlights, and subtle internal diagonal sheen of the designs.
class CosmicGlassCard extends StatelessWidget {
  const CosmicGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    const borderRadius = 32.0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x889928F5),
            blurRadius: 34,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Color(0x55C766FF),
            blurRadius: 16,
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: CustomPaint(
            painter: _GlassCardRimPainter(borderRadius: borderRadius),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0x664D1B86),
                    Color(0x52310E5E),
                    Color(0x60200643),
                    Color(0x6A3E1475),
                  ],
                  stops: [0.0, 0.38, 0.72, 1.0],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassCardRimPainter extends CustomPainter {
  const _GlassCardRimPainter({required this.borderRadius});

  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // Subtle internal diagonal light beam sweeping through the frosted glass.
    final sheenPath = Path()
      ..moveTo(size.width * 0.42, 0)
      ..lineTo(size.width * 0.78, 0)
      ..lineTo(size.width * 1.0, size.height * 0.72)
      ..lineTo(size.width * 0.74, size.height)
      ..close();

    canvas.drawPath(
      sheenPath,
      Paint()
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22)
        ..shader = ui.Gradient.linear(
          Offset(size.width * 0.55, 0),
          Offset(size.width * 0.85, size.height),
          const [
            Color(0x1EFFFFFF),
            Color(0x12D188FF),
            Color(0x008A2BE2),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // Luminous gradient card outline (brightest on top/bottom rims & corners).
    canvas.drawRRect(
      rrect.deflate(0.8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65
        ..shader = ui.Gradient.linear(
          Alignment.topLeft.alongSize(size),
          Alignment.bottomRight.alongSize(size),
          const [
            Color(0xE8FFFFFF),
            Color(0x99BA66FF),
            Color(0x668426E0),
            Color(0xDDFFFFFF),
          ],
          const [0.0, 0.34, 0.68, 1.0],
        ),
    );

    // Top-center and bottom-center rim specular hotspots.
    for (final y in [0.0, size.height]) {
      final center = Offset(size.width * 0.5, y);
      canvas.drawCircle(
        center,
        size.width * 0.16,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(
            center,
            size.width * 0.16,
            const [
              Color(0x99FFFFFF),
              Color(0x55D478FF),
              Color(0x00000000),
            ],
            const [0.0, 0.35, 1.0],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlassCardRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius;
}

/// Serif headline, subtitle, and centered star divider inside the auth cards.
class CosmicAuthHeader extends StatelessWidget {
  const CosmicAuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final titleSize = compact
        ? (screenW * 0.068).clamp(22.0, 28.0)
        : (screenW * 0.082).clamp(26.0, 34.0);
    final subSize = compact
        ? (screenW * 0.033).clamp(12.0, 13.5)
        : (screenW * 0.037).clamp(13.0, 15.5);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: titleSize,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.3,
              shadows: const [
                Shadow(
                  color: Color(0x66D68BFF),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: compact ? 4 : 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: subSize,
            height: compact ? 1.25 : 1.35,
            fontWeight: FontWeight.w400,
            color: const Color(0xFFE5DAF6),
          ),
        ),
        SizedBox(height: compact ? 8 : 12),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x00FFFFFF), Color(0x66E4C8FF)],
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: SizedBox(
                width: 12,
                height: 12,
                child: CustomPaint(painter: _MiniStarPainter()),
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x66E4C8FF), Color(0x00FFFFFF)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniStarPainter extends CustomPainter {
  const _MiniStarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = size.width * 0.5;
    final cw = r * 0.22;

    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx + cw, cy - cw, cx + r, cy)
      ..quadraticBezierTo(cx + cw, cy + cw, cx, cy + r)
      ..quadraticBezierTo(cx - cw, cy + cw, cx - r, cy)
      ..quadraticBezierTo(cx - cw, cy - cw, cx, cy - r)
      ..close();

    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.15,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = const Color(0xAADF8EFF),
    );
    canvas.drawPath(path, Paint()..color = const Color(0xFFF6E6FF));
  }

  @override
  bool shouldRepaint(covariant _MiniStarPainter oldDelegate) => false;
}

/// Pill-shaped translucent purple text field with leading icon and optional
/// password visibility toggle.
class CosmicTextField extends StatefulWidget {
  const CosmicTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.height = 50.0,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final double height;

  @override
  State<CosmicTextField> createState() => _CosmicTextFieldState();
}

class _CosmicTextFieldState extends State<CosmicTextField> {
  late bool _obscure;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _obscure = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) => setState(() => _hasFocus = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: widget.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: const Color(0x6A1B063A),
          border: Border.all(
            color: _hasFocus
                ? const Color(0xCCDF98FF)
                : const Color(0x52EBD6FF),
            width: _hasFocus ? 1.35 : 1.0,
          ),
          boxShadow: _hasFocus
              ? const [
                  BoxShadow(
                    color: Color(0x44B44CFF),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: TextField(
          controller: widget.controller,
          obscureText: _obscure,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textAlignVertical: TextAlignVertical.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w400,
          ),
          cursorColor: const Color(0xFFE59EFF),
          decoration: InputDecoration(
            isDense: true,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 0,
            ),
            hintText: widget.hintText,
            hintStyle: const TextStyle(
              color: Color(0xD8E8DCF8),
              fontSize: 14.5,
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 18, right: 12),
              child: Icon(
                widget.prefixIcon,
                color: const Color(0xFFF3EBFF),
                size: 20,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 46,
              minHeight: 24,
            ),
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    splashRadius: 18,
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xD8EFE5FF),
                      size: 20,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Vivid glowing neon-purple pill CTA button with centered label.
class CosmicGlowButton extends StatelessWidget {
  const CosmicGlowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52.0,
  });

  final String label;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFBA48FF),
            Color(0xFF931BFF),
            Color(0xFF6B0AD8),
          ],
          stops: [0.0, 0.48, 1.0],
        ),
        border: Border.all(
          color: const Color(0xDDF7DCFF),
          width: 1.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xB89E28FF),
            blurRadius: 22,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Color(0x66E482FF),
            blurRadius: 10,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(28),
          splashColor: const Color(0x33FFFFFF),
          highlightColor: const Color(0x1FFFFFFF),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Subtle top-edge specular sheen matching the button highlight.
              Positioned(
                top: 0,
                child: Container(
                  width: 140,
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const RadialGradient(
                      colors: [
                        Color(0x99FFFFFF),
                        Color(0x00FFFFFF),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flanked prompt and underlined glowing action link at the bottom of the card.
class CosmicAuthFooter extends StatelessWidget {
  const CosmicAuthFooter({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onActionTap,
    this.compact = false,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onActionTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x00FFFFFF), Color(0x4CE4C8FF)],
                  ),
                ),
              ),
            ),
            Flexible(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    prompt,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Color(0xD8DFD2F2),
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x4CE4C8FF), Color(0x00FFFFFF)],
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 3 : 6),
        GestureDetector(
          onTap: onActionTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: compact ? 2 : 4,
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(
                color: Color(0xFFD67CFF),
                fontSize: 17,
                fontWeight: FontWeight.w600,
                shadows: [
                  Shadow(
                    color: Color(0x66C85CFF),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
