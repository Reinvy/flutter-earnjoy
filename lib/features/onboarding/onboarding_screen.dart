import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/features/home/providers/user_provider.dart';
import 'widgets/onboarding_page1.dart';
import 'widgets/onboarding_page2.dart';
import 'widgets/onboarding_page3.dart';
import 'widgets/onboarding_page4.dart';
import 'widgets/onboarding_page5.dart';
import 'widgets/onboarding_progress_dots.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _nameController = TextEditingController();
  final Set<String> _selectedGoals = {};
  final _dreamRewardController = TextEditingController();
  String _dreamRewardEmoji = '🎁';
  int _activeSlotIndex = -1;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _dreamRewardController.dispose();
    super.dispose();
  }

  void _goNext() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeInOut,
    );
  }

  void _goBack() {
    if (_currentPage <= 0) return;
    HapticFeedback.selectionClick();
    _pageController.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOut,
    );
  }

  void _toggleGoal(String goal) {
    setState(() {
      if (_selectedGoals.contains(goal)) {
        _selectedGoals.remove(goal);
      } else if (_selectedGoals.length < 3) {
        _selectedGoals.add(goal);
      }
    });
  }

  Future<void> _complete() async {
    HapticFeedback.heavyImpact();
    await context.read<UserProvider>().completeOnboarding(
          name: _nameController.text,
          income: 0.0,
          rewardPercentage: 0.10,
          monthlyBudget: defaultMonthlyBudget,
          selectedGoals: _selectedGoals.toList(),
          dreamReward: _dreamRewardController.text.trim(),
          dreamRewardEmoji: _dreamRewardEmoji,
          preferredActiveHour: activeHourFromSlotIndex(_activeSlotIndex),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: _currentPage > 0
                        ? IconButton(
                            tooltip: 'Kembali',
                            onPressed: _goBack,
                            icon: const FaIcon(
                              FontAwesomeIcons.arrowLeft,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Center(
                      child: OnboardingProgressDots(
                        current: _currentPage,
                        total: 5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  OnboardingPage1(onNext: _goNext),
                  OnboardingPage2(
                    nameController: _nameController,
                    selectedGoals: _selectedGoals,
                    onGoalToggled: _toggleGoal,
                    onNext: _goNext,
                  ),
                  OnboardingPage3(
                    dreamRewardController: _dreamRewardController,
                    selectedCategoryEmoji: _dreamRewardEmoji,
                    onCategorySelected: (e) =>
                        setState(() => _dreamRewardEmoji = e),
                    onNext: _goNext,
                  ),
                  OnboardingPage4(
                    selectedSlotIndex: _activeSlotIndex,
                    onSlotSelected: (i) =>
                        setState(() => _activeSlotIndex = i),
                    onNext: _goNext,
                  ),
                  OnboardingPage5(
                    selectedGoals: _selectedGoals.toList(),
                    onComplete: _complete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
