import 'dart:ui' show ImageFilter;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

/// Overlay selebrasi setelah penukaran reward menggunakan package `confetti`.
class CelebrationOverlay extends StatefulWidget {
  final String rewardName;
  final VoidCallback onDismiss;

  const CelebrationOverlay({
    super.key,
    required this.rewardName,
    required this.onDismiss,
  });

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    _confetti.play();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: AppColors.background.withValues(alpha: 0.85),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenH),
              child: Column(
                children: [
                  const Spacer(),
                  CenteredIconBadge(
                    icon: FontAwesomeIcons.gift,
                    color: AppColors.primaryLight,
                    size: 100,
                    iconSize: 44,
                    circle: true,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Selamat!', style: AppText.displaySmall),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Kamu berhasil menukarkan reward:',
                    style: AppText.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.smd,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.glassBorderStrong),
                    ),
                    child: Text(
                      widget.rewardName,
                      style: AppText.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Kamu layak mendapatkannya!',
                    style: AppText.caption,
                  ),
                  const Spacer(),
                  AppGradientButton(
                    label: 'Selesai',
                    onTap: widget.onDismiss,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            emissionFrequency: 0.06,
            gravity: 0.14,
            colors: const [
              AppColors.primary,
              AppColors.primaryLight,
              AppColors.success,
              AppColors.info,
              Colors.white,
            ],
          ),
        ],
      ),
    );
  }
}
