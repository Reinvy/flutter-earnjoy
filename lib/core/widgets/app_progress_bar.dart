import 'package:flutter/material.dart';
import '../theme.dart';

/// Progress bar halus dengan gradient atau warna solid.
class AppProgressBar extends StatelessWidget {
  final double progress;
  final double height;
  final Gradient? gradient;
  final Color? color;
  final Color? trackColor;

  const AppProgressBar({
    super.key,
    required this.progress,
    this.height = 8,
    this.gradient,
    this.color,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: [
            Container(color: trackColor ?? AppColors.primaryDim),
            AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              alignment: Alignment.centerLeft,
              widthFactor: clamped,
              child: Container(
                decoration: BoxDecoration(
                  gradient: color == null
                      ? (gradient ?? AppGradients.progressFill)
                      : null,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
