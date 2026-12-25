import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

class OnboardingPage1 extends StatefulWidget {
  final VoidCallback onNext;

  const OnboardingPage1({super.key, required this.onNext});

  @override
  State<OnboardingPage1> createState() => _OnboardingPage1State();
}

class _OnboardingPage1State extends State<OnboardingPage1>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _fadeAnim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    );
    _scaleAnim = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.85, curve: Curves.elasticOut),
      ),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        children: [
          const Spacer(flex: 2),
          ScaleTransition(
            scale: _scaleAnim,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: CenteredIconBadge(
                icon: FontAwesomeIcons.bolt,
                color: Colors.white,
                gradient: AppGradients.primary,
                size: 112,
                iconSize: 48,
                circle: true,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.32),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FadeTransition(
            opacity: _fadeAnim,
            child: Text(
              'Selamat datang di\nEarnJoy.',
              style: AppText.displaySmall.copyWith(fontSize: 32, height: 1.2),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FadeTransition(
            opacity: _fadeAnim,
            child: const Text(
              'Kamu layak mendapat hadiah terbaik\n— cukup raih dengan usahamu sendiri.',
              style: AppText.body,
              textAlign: TextAlign.center,
            ),
          ),
          const Spacer(flex: 2),
          FadeTransition(
            opacity: _fadeAnim,
            child: const Column(
              children: [
                _FeatureHint(
                  icon: FontAwesomeIcons.trophy,
                  text: 'Catat aktivitas dan kumpulkan poin',
                ),
                SizedBox(height: AppSpacing.sm),
                _FeatureHint(
                  icon: FontAwesomeIcons.gift,
                  text: 'Tukar poin dengan reward impianmu',
                ),
                SizedBox(height: AppSpacing.sm),
                _FeatureHint(
                  icon: FontAwesomeIcons.fire,
                  text: 'Bangun streak, rutinitas, dan level',
                ),
              ],
            ),
          ),
          const Spacer(flex: 2),
          AppGradientButton(
            label: 'Mulai Pengaturan',
            icon: FontAwesomeIcons.arrowRight,
            onTap: widget.onNext,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _FeatureHint extends StatelessWidget {
  final FaIconData icon;
  final String text;

  const _FeatureHint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CenteredIconBadge(
          icon: icon,
          color: AppColors.primary,
          size: 34,
          iconSize: 14,
        ),
        const SizedBox(width: AppSpacing.smd),
        Text(text, style: AppText.body),
      ],
    );
  }
}
