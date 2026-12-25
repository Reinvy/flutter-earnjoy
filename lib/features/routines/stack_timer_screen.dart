import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_progress_bar.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/data/models/habit_stack.dart';
import 'package:earnjoy/features/routines/providers/habit_stack_provider.dart';

class StackTimerScreen extends StatefulWidget {
  final HabitStack stack;

  const StackTimerScreen({super.key, required this.stack});

  @override
  State<StackTimerScreen> createState() => _StackTimerScreenState();
}

class _StackTimerScreenState extends State<StackTimerScreen> {
  Timer? _timer;
  int _secondsRemaining = 0;
  int _totalSecondsForItem = 1;
  bool _isRunning = false;
  bool _isInit = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HabitStackProvider>().startStack(widget.stack);
      _setupTimerForCurrentItem();
      setState(() => _isInit = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setupTimerForCurrentItem() {
    final current = context.read<HabitStackProvider>().currentActiveItem;
    _timer?.cancel();
    if (current != null) {
      final secs = (current.durationMinutes * 60).clamp(1, 36000);
      setState(() {
        _totalSecondsForItem = secs;
        _secondsRemaining = secs;
        _isRunning = false;
      });
    }
  }

  void _toggleTimer() {
    HapticFeedback.selectionClick();
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
      } else {
        _completeCurrentStep();
      }
    });
  }

  void _completeCurrentStep({bool logActivityRecord = true}) {
    _timer?.cancel();
    HapticFeedback.mediumImpact();

    final provider = context.read<HabitStackProvider>();
    final finished =
        provider.completeCurrentItem(logActivityRecord: logActivityRecord);

    if (finished) {
      if (!mounted) return;
      setState(() => _allowPop = true);
      AppSnackBar.show(
        context,
        'Rutinitas "${widget.stack.name}" selesai! Bonus +${widget.stack.bonusPoints} pts.',
        type: AppSnackBarType.success,
      );
      Navigator.of(context).pop();
    } else {
      _setupTimerForCurrentItem();
    }
  }

  Future<void> _confirmExit() async {
    _timer?.cancel();
    setState(() => _isRunning = false);

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Rutinitas?'),
        content: const Text(
          'Progres sesi yang belum selesai tidak akan disimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjutkan'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (shouldExit == true && mounted) {
      context.read<HabitStackProvider>().cancelStack();
      setState(() => _allowPop = true);
      Navigator.of(context).pop();
    }
  }

  String get _formattedTime {
    final m = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInit) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmExit();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(widget.stack.name),
          leading: IconButton(
            tooltip: 'Keluar',
            onPressed: _confirmExit,
            icon: const FaIcon(FontAwesomeIcons.xmark, size: 18),
          ),
        ),
        body: Consumer<HabitStackProvider>(
          builder: (context, provider, _) {
            final activeStack = provider.activeStack ?? widget.stack;
            final items = provider.sortedItemsFor(activeStack);
            final currentItem = provider.currentActiveItem;

            if (currentItem == null || items.isEmpty) {
              return const Center(
                child: Text('Rutinitas selesai!', style: AppText.title),
              );
            }

            final stepProgress = provider.activeItemIndex / items.length;
            final timerProgress =
                1.0 - (_secondsRemaining / _totalSecondsForItem).clamp(0.0, 1.0);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    AppProgressBar(progress: stepProgress, height: 8),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Langkah ${provider.activeItemIndex + 1} dari ${items.length}',
                      style: AppText.caption,
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 260,
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 260,
                            height: 260,
                            child: CircularProgressIndicator(
                              value: timerProgress,
                              strokeWidth: 10,
                              backgroundColor: AppColors.surfaceHigh,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _isRunning
                                    ? AppColors.primary
                                    : AppColors.primaryLight,
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const FaIcon(
                                FontAwesomeIcons.stopwatch,
                                size: 28,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _formattedTime,
                                style: AppText.displayLarge.copyWith(
                                  fontSize: 54,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                child: Text(
                                  currentItem.activityTitle,
                                  style: AppText.title,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: AppSecondaryButton(
                            label: _isRunning ? 'Jeda' : 'Mulai',
                            icon: _isRunning
                                ? FontAwesomeIcons.pause
                                : FontAwesomeIcons.play,
                            color: _isRunning
                                ? AppColors.warning
                                : AppColors.primaryLight,
                            onTap: _toggleTimer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppGradientButton(
                            label: 'Selesai',
                            icon: FontAwesomeIcons.check,
                            onTap: () => _completeCurrentStep(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextButton(
                      onPressed: () =>
                          _completeCurrentStep(logActivityRecord: false),
                      child: const Text(
                        'Lewati langkah ini (tanpa poin)',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
