import 'dart:math' as math;
import 'dart:ui';

/// Layout geometry and cached winding S-path for Levels 1–9 inside the
/// scrollable progression track below the persistent Level 10 horizon.
class LevelMapLayout {
  LevelMapLayout._({
    required this.size,
    required this.nodes,
    required this.windingPath,
    required this.topExitPoint,
  });

  factory LevelMapLayout.fromSize(Size size, {required double bottomZoneHeight}) {
    final w = size.width;
    final h = size.height;
    final scaleBase = math.min(w, 460.0);

    // Level 1 starts near the bottom above the purple cloud bank.
    final level1Y = h - bottomZoneHeight;
    // Level 9 sits cleanly near the top of the scrollable track so it meets
    // the Level 10 treasure chest platform when scrolled to the top.
    final level9Y = math.max(scaleBase * 0.16, 68.0);
    final spanY = math.max(level1Y - level9Y, 8 * 96.0);
    final stepY = spanY / 8.0;

    // Alternating left/right x-fractions:
    // Level 1 (odd) on the right, Level 2 (even) on the left, ..., Level 9 (odd) on the right.
    final nodes = List<LevelNodePlacement>.generate(9, (index) {
      final level = index + 1;
      final isRight = level.isOdd;
      final progress = index / 8.0;

      final xFrac = isRight
          ? lerpDouble(0.695, 0.640, progress)!
          : lerpDouble(0.325, 0.365, progress)!;
      final radius = scaleBase * lerpDouble(0.092, 0.068, progress)!;
      final y = level1Y - index * stepY;

      return LevelNodePlacement(
        level: level,
        center: Offset(w * xFrac, y),
        radius: radius,
      );
    });

    final topExitPoint = Offset(w * 0.500, 0.0);
    final windingPath = _buildWindingPath(
      w: w,
      nodes: nodes,
      topExitPoint: topExitPoint,
    );

    return LevelMapLayout._(
      size: size,
      nodes: nodes,
      windingPath: windingPath,
      topExitPoint: topExitPoint,
    );
  }

  /// Height of the persistent upper cosmic horizon hosting the mosque,
  /// hanging lanterns, and Level 10 treasure chest.
  static double computeHorizonHeight(
    double viewportWidth,
    double viewportHeight,
  ) {
    final preferred = math.min(viewportHeight * 0.275, viewportWidth * 0.62);
    return preferred.clamp(196.0, 260.0);
  }

  /// Bottom clearance so Level 1 sits cleanly above the bottom clouds while
  /// leaving room for exactly 4 levels in the visible viewport.
  static double computeBottomZoneHeight(double viewportWidth) {
    final scaleBase = math.min(viewportWidth, 460.0);
    return math.max(scaleBase * 0.36, 152.0);
  }

  /// Total scrollable track height for Levels 1–9, calibrated so 4 full
  /// levels fit cleanly inside the visible viewport at once.
  static double computeScrollTrackHeight({
    required double viewportWidth,
    required double viewportHeight,
    required double horizonHeight,
  }) {
    final scaleBase = math.min(viewportWidth, 460.0);
    final trackTop = horizonHeight * 0.86;
    final visibleTrackH = math.max(viewportHeight - trackTop, 360.0);
    final bottomZone = computeBottomZoneHeight(viewportWidth);
    final topClearance = math.max(visibleTrackH * 0.16, 98.0);
    final stepSpacing =
        ((visibleTrackH - bottomZone - topClearance) / 3.0).clamp(100.0, 140.0);
    final topPad = math.max(scaleBase * 0.16, 68.0);
    final contentHeight = topPad + stepSpacing * 8.0 + bottomZone;
    return math.max(visibleTrackH, contentHeight);
  }

  final Size size;
  final List<LevelNodePlacement> nodes;
  final Path windingPath;
  final Offset topExitPoint;

  static Path _buildWindingPath({
    required double w,
    required List<LevelNodePlacement> nodes,
    required Offset topExitPoint,
  }) {
    final path = Path()..moveTo(nodes.first.center.dx, nodes.first.center.dy);

    for (var i = 0; i < nodes.length - 1; i++) {
      final curr = nodes[i].center;
      final next = nodes[i + 1].center;
      final midY = (curr.dy + next.dy) * 0.5;
      final goingLeft = next.dx < curr.dx;

      final ctrl1X = goingLeft ? curr.dx - w * 0.04 : curr.dx - w * 0.11;
      final ctrl2X = goingLeft ? next.dx - w * 0.01 : next.dx + w * 0.06;

      path.cubicTo(
        ctrl1X,
        midY - (curr.dy - next.dy) * 0.12,
        ctrl2X,
        midY + (curr.dy - next.dy) * 0.12,
        next.dx,
        next.dy,
      );
    }

    // Final winding curve from Level 9 (right) up to the Level 10 chest entry.
    final p9 = nodes.last.center;
    final midY = (p9.dy + topExitPoint.dy) * 0.5;
    path.cubicTo(
      p9.dx + w * 0.04,
      midY - (p9.dy - topExitPoint.dy) * 0.10,
      topExitPoint.dx - w * 0.06,
      midY + (p9.dy - topExitPoint.dy) * 0.10,
      topExitPoint.dx,
      topExitPoint.dy,
    );

    return path;
  }
}

class LevelNodePlacement {
  const LevelNodePlacement({
    required this.level,
    required this.center,
    required this.radius,
  });

  final int level;
  final Offset center;
  final double radius;
}
