import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme.dart';

/// Kontainer ikon yang selalu memusatkan `FaIcon` secara presisi (fix off-center).
class CenteredIconBadge extends StatelessWidget {
  final FaIconData icon;
  final Color color;
  final Color? backgroundColor;
  final Gradient? gradient;
  final double size;
  final double iconSize;
  final bool circle;
  final double borderRadius;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;

  const CenteredIconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.primary,
    this.backgroundColor,
    this.gradient,
    this.size = 42,
    this.iconSize = 18,
    this.circle = false,
    this.borderRadius = AppRadius.sm,
    this.border,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: gradient == null
            ? (backgroundColor ?? color.withValues(alpha: 0.14))
            : null,
        gradient: gradient,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: boxShadow,
      ),
      child: Center(
        child: FaIcon(icon, color: color, size: iconSize),
      ),
    );
  }
}
