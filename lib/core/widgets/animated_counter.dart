import 'package:flutter/material.dart';
import '../extensions.dart';

/// Animasi penghitung angka halus (untuk saldo poin di Beranda & Wallet Reward).
class AnimatedCounter extends StatelessWidget {
  final double value;
  final TextStyle style;
  final Duration duration;
  final String Function(double value)? formatter;
  final String suffix;

  const AnimatedCounter({
    super.key,
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 550),
    this.formatter,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, animatedValue, __) {
        final text = formatter != null
            ? formatter!(animatedValue)
            : animatedValue.toPointsLabel;
        return Text('$text$suffix', style: style);
      },
    );
  }
}
