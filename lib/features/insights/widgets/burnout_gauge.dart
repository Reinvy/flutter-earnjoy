import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/domain/services/burnout_service.dart';

class BurnoutGauge extends StatelessWidget {
  final double score;
  final BurnoutStatus status;

  const BurnoutGauge({
    super.key,
    required this.score,
    required this.status,
  });

  static Color colorForStatus(BurnoutStatus status) {
    return switch (status) {
      BurnoutStatus.healthy => AppColors.success,
      BurnoutStatus.attention => AppColors.warning,
      BurnoutStatus.fatigue => AppColors.warning,
      BurnoutStatus.burnout => AppColors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = colorForStatus(status);
    final label = AppStrings.burnoutStatusLabel(status.name);

    return Column(
      children: [
        SizedBox(
          height: 150,
          width: double.infinity,
          child: CustomPaint(
            painter: _GaugePainter(score: score, color: color),
            child: Align(
              alignment: const Alignment(0, 0.45),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    score.toStringAsFixed(0),
                    style: AppText.displaySmall.copyWith(
                      color: color,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '$label · /100',
                    style: AppText.caption.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: const [
            _ZoneDot(label: 'Sehat', color: AppColors.success),
            _ZoneDot(label: 'Perhatian', color: AppColors.warning),
            _ZoneDot(label: 'Kelelahan', color: AppColors.error),
          ],
        ),
      ],
    );
  }
}

class _ZoneDot extends StatelessWidget {
  final String label;
  final Color color;

  const _ZoneDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppText.caption.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double score;
  final Color color;

  _GaugePainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.78;
    // Responsif agar tidak overflow di tablet / layar lanskap
    final radius = math.min(size.width * 0.36, size.height * 0.62);
    const startAngle = math.pi;
    const sweepAll = math.pi;

    final trackPaint = Paint()
      ..color = AppColors.textDisabled.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      startAngle,
      sweepAll,
      false,
      trackPaint,
    );

    final filledPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      startAngle,
      sweepAll * (score / 100).clamp(0.0, 1.0),
      false,
      filledPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.score != score || old.color != color;
}
