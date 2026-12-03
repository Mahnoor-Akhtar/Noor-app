import 'dart:math' as math;
import 'dart:ui';

/// Shared responsive geometry calculations so every splash layer aligns
/// seamlessly across phones and tablets while matching the Splash.png ratios.
class SplashLayout {
  const SplashLayout._({
    required this.size,
    required this.orbCenter,
    required this.orbRadius,
    required this.archTopY,
    required this.archHalfWidth,
    required this.archHeight,
  });

  factory SplashLayout.fromSize(Size size) {
    final orbCenter = Offset(size.width * 0.5, size.height * 0.493);
    final orbRadius = math.min(size.width * 0.289, size.height * 0.174);
    final archHalfWidth = math.min(size.width * 0.438, size.height * 0.30);
    final archHeight = size.height * 0.40;
    return SplashLayout._(
      size: size,
      orbCenter: orbCenter,
      orbRadius: orbRadius,
      archTopY: 0.0,
      archHalfWidth: archHalfWidth,
      archHeight: archHeight,
    );
  }

  final Size size;
  final Offset orbCenter;
  final double orbRadius;
  final double archTopY;
  final double archHalfWidth;
  final double archHeight;
}
