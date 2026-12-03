import 'package:flutter/material.dart';

import '../../auth/widgets/cosmic_glass_card.dart';
import '../models/prayer_progress.dart';
import '../painters/prayer_icons_painter.dart';

/// Glassmorphism progress card showing a flanked Serif header (`My Progress`
/// or `Partner's Progress`) and 5 Islamic-arch prayer tiles with status badges.
class PrayerProgressCard extends StatelessWidget {
  const PrayerProgressCard({
    super.key,
    required this.title,
    required this.headerIcon,
    required this.progress,
    this.onPrayerTap,
  });

  final String title;
  final IconData headerIcon;
  final DailyPrayerProgress progress;
  final ValueChanged<PrayerName>? onPrayerTap;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final titleSize = (screenW * 0.056).clamp(18.0, 23.0);

    return CosmicGlassCard(
      padding: EdgeInsets.fromLTRB(
        (screenW * 0.036).clamp(10.0, 16.0),
        14,
        (screenW * 0.036).clamp(10.0, 16.0),
        16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0x00FFFFFF), Color(0x55E4C8FF)],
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          headerIcon,
                          color: const Color(0xFFF3EBFF),
                          size: titleSize * 0.96,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          title,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: titleSize,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0x55E4C8FF), Color(0x00FFFFFF)],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _CardProgressBar(progress: progress),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < PrayerName.values.length; i++) ...[
                if (i > 0) SizedBox(width: (screenW * 0.016).clamp(4.0, 8.0)),
                Expanded(
                  child: _PrayerArchTile(
                    prayer: PrayerName.values[i],
                    status: progress.statusOf(PrayerName.values[i]),
                    onTap: onPrayerTap != null
                        ? () => onPrayerTap!(PrayerName.values[i])
                        : null,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CardProgressBar extends StatelessWidget {
  const _CardProgressBar({required this.progress});

  final DailyPrayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final completed = PrayerName.values.where((p) {
      final s = progress.statusOf(p);
      return s == PrayerStatus.onTime || s == PrayerStatus.late;
    }).length;
    final ratio = completed / PrayerName.values.length;

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 6,
              color: const Color(0x33FFFFFF),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: ratio.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00E676), Color(0xFFB388FF)],
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x8800E676),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$completed/5',
          style: const TextStyle(
            color: Color(0xFFEBD9FF),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PrayerArchTile extends StatelessWidget {
  const _PrayerArchTile({
    required this.prayer,
    required this.status,
    this.onTap,
  });

  final PrayerName prayer;
  final PrayerStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final iconSize = (screenW * 0.078).clamp(24.0, 34.0);
    final badgeSize = (screenW * 0.088).clamp(26.0, 36.0);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: CustomPaint(
        painter: PrayerArchBorderPainter(isInteractive: onTap != null),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: iconSize,
                height: iconSize,
                child: CustomPaint(
                  painter: PrayerSymbolPainter(prayer: prayer),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  prayer.label,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _StatusCircleBadge(status: status, size: badgeSize),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCircleBadge extends StatelessWidget {
  const _StatusCircleBadge({
    required this.status,
    required this.size,
  });

  final PrayerStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final List<Color> gradient;
    final Color glowColor;
    final IconData icon;

    switch (status) {
      case PrayerStatus.onTime:
        gradient = const [Color(0xFF00F080), Color(0xFF00B856)];
        glowColor = const Color(0xAA00E676);
        icon = Icons.check_rounded;
      case PrayerStatus.late:
        gradient = const [Color(0xFFFFD84D), Color(0xFFFF9100)];
        glowColor = const Color(0xAAFFB300);
        icon = Icons.access_time_filled_rounded;
      case PrayerStatus.missed:
        gradient = const [Color(0xFFFF6666), Color(0xFFD50022)];
        glowColor = const Color(0xAAFF5252);
        icon = Icons.close_rounded;
      case PrayerStatus.pending:
        gradient = const [Color(0xFF47207A), Color(0xFF280D4F)];
        glowColor = const Color(0x669C3EFF);
        icon = Icons.more_horiz_rounded;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.72),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor,
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: size * 0.56,
      ),
    );
  }
}
