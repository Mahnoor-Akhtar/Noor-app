import 'package:flutter/material.dart';

import '../models/auth_form_data.dart';
import '../painters/ambient_atmosphere_painter.dart';
import '../painters/cosmic_environment_painter.dart';
import '../painters/noor_orb_logo_painter.dart';

/// Shared cosmic Islamic night-sky backdrop used by both Sign Up and Sign In
/// screens, combining static mosque/lantern architecture with subtle ambient
/// star twinkling, drifting clouds, and gentle orb breathing (zero rotation).
class CosmicAuthBackdrop extends StatefulWidget {
  const CosmicAuthBackdrop({
    super.key,
    required this.variant,
  });

  final CosmicAuthVariant variant;

  @override
  State<CosmicAuthBackdrop> createState() => _CosmicAuthBackdropState();
}

class _CosmicAuthBackdropState extends State<CosmicAuthBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late AmbientAtmospherePainter _atmospherePainter;
  late final NoorOrbLogoPainter _orbLogoPainter;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    _atmospherePainter = AmbientAtmospherePainter(
      variant: widget.variant,
      ambientAnimation: _ambientController,
    );
    _orbLogoPainter = NoorOrbLogoPainter(
      ambientAnimation: _ambientController,
    );
  }

  @override
  void didUpdateWidget(covariant CosmicAuthBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.variant != widget.variant) {
      _atmospherePainter = AmbientAtmospherePainter(
        variant: widget.variant,
        ambientAnimation: _ambientController,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _ambientController.stop();
    } else if (!_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Static night sky, scalloped arch, mosque silhouette, and lanterns.
        RepaintBoundary(
          child: CustomPaint(
            painter: CosmicEnvironmentPainter(variant: widget.variant),
            isComplex: true,
            willChange: false,
          ),
        ),

        // Subtle animated stars, glowing particles, clouds, and bottom waves/clouds.
        RepaintBoundary(
          child: CustomPaint(
            painter: _atmospherePainter,
            willChange: true,
          ),
        ),

        // Glowing Noor circular orb & non-rotating interlocking crescents.
        RepaintBoundary(
          child: CustomPaint(
            painter: _orbLogoPainter,
            willChange: true,
          ),
        ),
      ],
    );
  }
}
