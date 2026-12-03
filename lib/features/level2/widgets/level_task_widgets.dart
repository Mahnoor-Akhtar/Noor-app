import 'package:flutter/material.dart';

import '../../daily_prayer/painters/daily_prayer_icons_painter.dart';
import '../../progress/models/prayer_progress.dart';
import '../painters/level2_card_painters.dart';

/// Glowing emerald-green circular checkmark badge used across Level 2 and Level 3.
class GreenCheckBadge extends StatelessWidget {
  const GreenCheckBadge({
    super.key,
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF34F575),
            Color(0xFF0DC149),
          ],
        ),
        border: Border.all(
          color: const Color(0xCC98FFBA),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x991FE864),
            blurRadius: 8,
          ),
        ],
      ),
      child: Icon(
        Icons.check_rounded,
        color: Colors.white,
        size: size * 0.66,
      ),
    );
  }
}

/// Interactive "Done" pill button that transitions into the pressed emerald-green
/// completed/tick state when tapped.
class LevelDoneButton extends StatelessWidget {
  const LevelDoneButton({
    super.key,
    required this.isCompleted,
    required this.onTap,
    this.height = 44,
    this.fullWidth = true,
  });

  final bool isCompleted;
  final VoidCallback onTap;
  final double height;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 160),
        scale: isCompleted ? 0.96 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: height,
          width: fullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: fullWidth ? 16 : 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isCompleted
                  ? const [
                      Color(0xFF13B850),
                      Color(0xFF0A7D33),
                    ]
                  : const [
                      Color(0xFF47D4FF),
                      Color(0xFF0088FF),
                    ],
            ),
            border: Border.all(
              color: isCompleted
                  ? const Color(0xFF8CFFB2)
                  : const Color(0xFFB5F0FF),
              width: isCompleted ? 1.8 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isCompleted
                    ? const Color(0xAA1FE864)
                    : const Color(0xAA18AEFF),
                blurRadius: isCompleted ? 14 : 18,
                spreadRadius: isCompleted ? 0.5 : 1.0,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCompleted) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 19,
                ),
                const SizedBox(width: 7),
              ],
              Text(
                'Done',
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fullWidth ? 17.5 : 15.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row of 5 arched prayer tiles (Fajr, Zuhr, Asr, Maghrib, Isha) matching
/// `assets/2.png` with optional per-prayer tap callback.
class PrayerArchRow extends StatelessWidget {
  const PrayerArchRow({
    super.key,
    this.keyPrefix = 'prayer_tile',
    this.onPrayerTap,
  });

  final String keyPrefix;
  final ValueChanged<PrayerName>? onPrayerTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < PrayerName.values.length; i++) ...[
          Expanded(
            child: _PrayerMiniArchTile(
              key: Key('${keyPrefix}_${PrayerName.values[i].name}'),
              prayer: PrayerName.values[i],
              onTap: onPrayerTap == null
                  ? null
                  : () => onPrayerTap!(PrayerName.values[i]),
            ),
          ),
          if (i < PrayerName.values.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _PrayerMiniArchTile extends StatelessWidget {
  const _PrayerMiniArchTile({
    super.key,
    required this.prayer,
    this.onTap,
  });

  final PrayerName prayer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        CustomPaint(
          painter: const PrayerArchTilePainter(),
          child: SizedBox(
            height: 92,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 15, 4, 15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DailyPrayerRowIcon(prayer: prayer, size: 32),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      prayer.label,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Positioned(
          bottom: -9,
          child: GreenCheckBadge(size: 19),
        ),
      ],
    );

    if (onTap == null) return tile;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: tile,
    );
  }
}

/// Reusable Tahajjud glass card matching Level 2 (`assets/2.png`) with the
/// golden filigree crescent moon, clouds, divider, and Done -> completed state.
class TahajjudTaskCard extends StatelessWidget {
  const TahajjudTaskCard({
    super.key,
    required this.ambientAnimation,
    required this.isCompleted,
    required this.onDoneTap,
    required this.doneButtonKey,
    required this.completedBadgeKey,
    required this.completedLabelKey,
  });

  final Animation<double> ambientAnimation;
  final bool isCompleted;
  final VoidCallback onDoneTap;
  final Key doneButtonKey;
  final Key completedBadgeKey;
  final Key completedLabelKey;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isCompleted
              ? const [Color(0xAA162E5A), Color(0xBB102B3D)]
              : const [Color(0xAA191B5A), Color(0xBB160E46)],
        ),
        border: Border.all(
          color: isCompleted
              ? const Color(0xAA5FF595)
              : const Color(0x559AC2FF),
          width: isCompleted ? 1.35 : 1.0,
        ),
        boxShadow: isCompleted
            ? const [
                BoxShadow(
                  color: Color(0x441FE864),
                  blurRadius: 16,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: TahajjudCrescentCardPainter(
          ambientAnimation: ambientAnimation,
          isCompleted: isCompleted,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 18, 16, 18),
          child: Row(
            children: [
              // Space reserved for the glowing golden filigree crescent moon.
              const Expanded(flex: 46, child: SizedBox(height: 112)),
              const SizedBox(width: 8),
              Expanded(
                flex: 54,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Tahajjud',
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'serif',
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                                shadows: [
                                  Shadow(
                                    color: Color(0x66FFE2A8),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (isCompleted) ...[
                          const SizedBox(width: 8),
                          GreenCheckBadge(
                            key: completedBadgeKey,
                            size: 22,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    const SizedBox(
                      height: 12,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: TahajjudDividerPainter(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    LevelDoneButton(
                      key: doneButtonKey,
                      isCompleted: isCompleted,
                      onTap: onDoneTap,
                    ),
                    if (isCompleted) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Completed',
                        key: completedLabelKey,
                        style: const TextStyle(
                          color: Color(0xFF8CFFAF),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable horizontal task card for Quran, Darood, and Sunnat tasks across
/// Level 3 and Level 5, with a "Done" button that transitions to the green
/// completed/tick state.
class LevelActionTaskCard extends StatelessWidget {
  const LevelActionTaskCard({
    super.key,
    required this.leading,
    required this.eyebrow,
    required this.eyebrowColor,
    required this.title,
    required this.isCompleted,
    required this.doneButtonKey,
    required this.completedBadgeKey,
    required this.completedLabelKey,
    required this.onDoneTap,
    this.isHighlighted = false,
    this.highlightTheme = LevelCardTheme.emerald,
    this.customHighlightColor,
  });

  final Widget leading;
  final String eyebrow;
  final Color eyebrowColor;
  final String title;
  final bool isCompleted;
  final Key doneButtonKey;
  final Key completedBadgeKey;
  final Key completedLabelKey;
  final VoidCallback onDoneTap;
  final bool isHighlighted;
  final LevelCardTheme highlightTheme;
  final Color? customHighlightColor;

  @override
  Widget build(BuildContext context) {
    final customAccent =
        (isHighlighted && !isCompleted) ? customHighlightColor : null;
    final useGoldHighlight = customAccent == null &&
        isHighlighted &&
        !isCompleted &&
        highlightTheme == LevelCardTheme.gold;
    final useEmerald = isCompleted ||
        (customAccent == null &&
            isHighlighted &&
            highlightTheme == LevelCardTheme.emerald);

    final gradientColors = useEmerald
        ? const [
            Color(0xB8184B42),
            Color(0xC0123A3B),
            Color(0xB80E2E38),
          ]
        : customAccent != null
            ? [
                Color.lerp(const Color(0xFF1A1754), customAccent, 0.28)!
                    .withValues(alpha: 0.78),
                Color.lerp(const Color(0xFF141145), customAccent, 0.18)!
                    .withValues(alpha: 0.82),
                const Color(0xB8140C3A),
              ]
            : useGoldHighlight
                ? const [
                    Color(0xB8643B14),
                    Color(0xC0482414),
                    Color(0xB82D1426),
                  ]
                : const [
                    Color(0x8C23195C),
                    Color(0x9C18104B),
                    Color(0x8C150C40),
                  ];

    final borderColor = isCompleted
        ? const Color(0xFF6DFF9C)
        : useEmerald
            ? const Color(0xE862FF96)
            : customAccent != null
                ? Color.lerp(customAccent, Colors.white, 0.35)!
                    .withValues(alpha: 0.90)
                : useGoldHighlight
                    ? const Color(0xE8FFD26A)
                    : const Color(0x559AB4FF);

    final dividerColor = useEmerald
        ? const Color(0x557EFFAA)
        : customAccent != null
            ? customAccent.withValues(alpha: 0.42)
            : useGoldHighlight
                ? const Color(0x55FFD27D)
                : const Color(0x40CBB4FF);

    final shadow = useEmerald
        ? const [
            BoxShadow(
              color: Color(0x5522E85E),
              blurRadius: 16,
              spreadRadius: 0.5,
            ),
          ]
        : customAccent != null
            ? [
                BoxShadow(
                  color: customAccent.withValues(alpha: 0.36),
                  blurRadius: 16,
                  spreadRadius: 0.5,
                ),
              ]
            : useGoldHighlight
                ? const [
                    BoxShadow(
                      color: Color(0x55FFA826),
                      blurRadius: 16,
                      spreadRadius: 0.5,
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x284060D0),
                      blurRadius: 12,
                    ),
                  ];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: gradientColors,
        ),
        border: Border.all(
          color: borderColor,
          width: (useEmerald || useGoldHighlight) ? 1.45 : 1.0,
        ),
        boxShadow: shadow,
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 8),
          Container(
            width: 1,
            height: 54,
            color: dividerColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          eyebrow,
                          maxLines: 1,
                          style: TextStyle(
                            color: eyebrowColor,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (isCompleted) ...[
                      const SizedBox(width: 5),
                      GreenCheckBadge(key: completedBadgeKey, size: 16),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 2,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LevelDoneButton(
                key: doneButtonKey,
                isCompleted: isCompleted,
                onTap: onDoneTap,
                height: 38,
                fullWidth: false,
              ),
              if (isCompleted) ...[
                const SizedBox(height: 4),
                Text(
                  'Completed',
                  key: completedLabelKey,
                  style: const TextStyle(
                    color: Color(0xFF8CFFAF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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
