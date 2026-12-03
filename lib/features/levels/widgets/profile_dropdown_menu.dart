import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Shows the compact purple glassmorphism dropdown menu anchored beneath the
/// top-left Settings icon button.
Future<void> showProfileGlassMenu(
  BuildContext context, {
  required VoidCallback onInviteFriendTap,
  VoidCallback? onProgressTap,
  VoidCallback? onCalendarTap,
  VoidCallback? onSignOutTap,
}) {
  final topInset = MediaQuery.paddingOf(context).top;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close menu',
    barrierColor: const Color(0x28050010),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (dialogContext, _, _) {
      return Stack(
        children: [
          Positioned(
            top: topInset + 64,
            left: 14,
            child: Material(
              color: Colors.transparent,
              child: _ProfileGlassMenuCard(
                onInviteFriendTap: () {
                  Navigator.of(dialogContext).pop();
                  onInviteFriendTap();
                },
                onProgressTap: () {
                  Navigator.of(dialogContext).pop();
                  onProgressTap?.call();
                },
                onCalendarTap: () {
                  Navigator.of(dialogContext).pop();
                  onCalendarTap?.call();
                },
                onSignOutTap: () {
                  Navigator.of(dialogContext).pop();
                  onSignOutTap?.call();
                },
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          alignment: Alignment.topLeft,
          child: child,
        ),
      );
    },
  );
}

class _ProfileGlassMenuCard extends StatelessWidget {
  const _ProfileGlassMenuCard({
    required this.onInviteFriendTap,
    required this.onProgressTap,
    required this.onCalendarTap,
    required this.onSignOutTap,
  });

  final VoidCallback onInviteFriendTap;
  final VoidCallback onProgressTap;
  final VoidCallback onCalendarTap;
  final VoidCallback onSignOutTap;

  @override
  Widget build(BuildContext context) {
    const borderRadius = 20.0;

    return Container(
      width: 214,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA8E24F5),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xD84B1886),
                  Color(0xE025084A),
                ],
              ),
              border: Border.all(
                color: const Color(0x88E8C8FF),
                width: 1.25,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MenuOptionTile(
                  icon: Icons.group_add_rounded,
                  label: 'Invite Friend',
                  isHighlighted: true,
                  onTap: onInviteFriendTap,
                ),
                const _MenuDivider(),
                _MenuOptionTile(
                  icon: Icons.auto_awesome_rounded,
                  label: 'My Progress',
                  onTap: onProgressTap,
                ),
                const _MenuDivider(),
                _MenuOptionTile(
                  icon: Icons.calendar_month_rounded,
                  label: 'Calendar',
                  onTap: onCalendarTap,
                ),
                const _MenuDivider(),
                _MenuOptionTile(
                  icon: Icons.logout_rounded,
                  label: 'Sign Out',
                  onTap: onSignOutTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0x00FFFFFF),
            Color(0x38E4C8FF),
            Color(0x00FFFFFF),
          ],
        ),
      ),
    );
  }
}

class _MenuOptionTile extends StatelessWidget {
  const _MenuOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isHighlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: const Color(0x33FFFFFF),
        highlightColor: const Color(0x22D688FF),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: isHighlighted
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: const Color(0x2A9D38F8),
                )
              : null,
          child: Row(
            children: [
              Icon(
                icon,
                color: isHighlighted
                    ? const Color(0xFFFBEBFF)
                    : const Color(0xFFDDC8F8),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight:
                        isHighlighted ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              if (isHighlighted)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFE6B4FF),
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
