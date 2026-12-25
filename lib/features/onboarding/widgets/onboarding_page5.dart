import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/app_icon_registry.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/features/home/providers/activity_provider.dart';

class OnboardingPage5 extends StatefulWidget {
  final List<String> selectedGoals;
  final VoidCallback onComplete;

  const OnboardingPage5({
    super.key,
    required this.selectedGoals,
    required this.onComplete,
  });

  @override
  State<OnboardingPage5> createState() => _OnboardingPage5State();
}

class _OnboardingPage5State extends State<OnboardingPage5> {
  late final ConfettiController _confetti;
  bool _logged = false;
  String? _selectedPresetTitle;
  double _earnedPoints = 0;

  List<Map<String, dynamic>> get _relevantPresets {
    if (widget.selectedGoals.isEmpty) return presetActivities;

    final goalCategories = <String>{};
    for (final goal in widget.selectedGoals) {
      switch (goal) {
        case 'Work':
          goalCategories.add('Work');
        case 'Study':
          goalCategories.add('Study');
        case 'Health':
          goalCategories.add('Health');
        case 'Balance':
          goalCategories.addAll(['Health', 'Hobby']);
        case 'Finance':
          goalCategories.addAll(['Work', 'Study']);
      }
    }

    final filtered = presetActivities
        .where((p) => goalCategories.contains(p['category'] as String))
        .toList();
    return filtered.isEmpty ? presetActivities : filtered;
  }

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _logActivity(Map<String, dynamic> preset) {
    if (_logged) return;
    HapticFeedback.heavyImpact();

    final activityProvider = context.read<ActivityProvider>();
    final categoryName = preset['category'] as String;
    final categoryId = activityProvider.getCategoryIdByName(categoryName);

    if (categoryId == null) {
      widget.onComplete();
      return;
    }

    final result = activityProvider.logActivity(
      title: preset['title'] as String,
      categoryId: categoryId,
      durationMinutes: preset['durationMinutes'] as int,
    );

    if (!mounted) return;
    setState(() {
      _logged = true;
      _earnedPoints = result?.points ?? 0;
      _selectedPresetTitle = preset['title'] as String;
    });
    _confetti.play();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.md),
              const Center(
                child: CenteredIconBadge(
                  icon: FontAwesomeIcons.rocket,
                  color: Colors.white,
                  gradient: AppGradients.primary,
                  size: 72,
                  iconSize: 28,
                  circle: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!_logged) ...[
                const Center(
                  child: Text(
                    'Catat Aktivitas\nPertamamu!',
                    style: AppText.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                const Center(
                  child: Text(
                    'Pilih satu aktivitas untuk mulai mengumpulkan poin.',
                    style: AppText.body,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text('Rekomendasi untukmu', style: AppText.title),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: ListView.separated(
                    itemCount: _relevantPresets.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final p = _relevantPresets[i];
                      final cat = p['category'] as String;
                      final weight = categoryWeights[cat] ?? 1.0;
                      final pts = (p['durationMinutes'] as int) * weight;
                      final color = AppColors.activityColorFor(cat);
                      return AppCard(
                        onTap: () => _logActivity(p),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.smd,
                        ),
                        child: Row(
                          children: [
                            CenteredIconBadge(
                              icon: AppIconRegistry.iconForCategory(
                                null,
                                fallbackName: cat,
                              ),
                              color: color,
                              size: 40,
                              iconSize: 16,
                            ),
                            const SizedBox(width: AppSpacing.smd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p['title'] as String,
                                    style: AppText.subtitle,
                                  ),
                                  Text(
                                    '${AppStrings.activityCategoryLabel(cat)} · ${p['durationMinutes']} menit',
                                    style: AppText.caption,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppGradients.primary,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.full),
                              ),
                              child: Text(
                                '+${pts.toStringAsFixed(0)} pts',
                                style: AppText.label.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: widget.onComplete,
                    child: const Text(
                      'Lewati, catat nanti',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ] else ...[
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.5, end: 1.0),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.elasticOut,
                        builder: (_, v, child) =>
                            Transform.scale(scale: v, child: child),
                        child: const CenteredIconBadge(
                          icon: FontAwesomeIcons.check,
                          color: Colors.white,
                          gradient: AppGradients.primary,
                          size: 96,
                          iconSize: 42,
                          circle: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        '+${_earnedPoints.toStringAsFixed(0)} poin pertamamu!',
                        style: AppText.displaySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '"$_selectedPresetTitle" berhasil dicatat.\nPerjalanan streakmu dimulai hari ini!',
                        style: AppText.body,
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(),
                      AppGradientButton(
                        label: 'Mulai EarnJoy!',
                        icon: FontAwesomeIcons.rocket,
                        onTap: widget.onComplete,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        ConfettiWidget(
          confettiController: _confetti,
          blastDirectionality: BlastDirectionality.explosive,
          particleDrag: 0.05,
          emissionFrequency: 0.07,
          numberOfParticles: 24,
          gravity: 0.1,
          colors: const [
            AppColors.primary,
            AppColors.gradientEnd,
            AppColors.warning,
            AppColors.success,
            Colors.white,
          ],
        ),
      ],
    );
  }
}
