import 'dart:async';

import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/app/main_shell.dart';
import 'package:earnjoy/features/home/providers/user_provider.dart';
import 'package:earnjoy/features/onboarding/onboarding_screen.dart';

/// Aksi deep-link yang diparsing dari widget layar utama atau shortcut Android.
sealed class DeepLinkAction {
  final int requestId;
  const DeepLinkAction(this.requestId);
}

final class SwitchTabAction extends DeepLinkAction {
  final int tabIndex;
  const SwitchTabAction(super.requestId, this.tabIndex);
}

final class QuickLogDeepLinkAction extends DeepLinkAction {
  final String? title;
  final String? category;
  final int? durationMinutes;

  const QuickLogDeepLinkAction(
    super.requestId, {
    this.title,
    this.category,
    this.durationMinutes,
  });
}

class RootRouter extends StatefulWidget {
  const RootRouter({super.key});

  @override
  State<RootRouter> createState() => _RootRouterState();
}

class _RootRouterState extends State<RootRouter> {
  StreamSubscription<Uri?>? _widgetClickSub;
  DeepLinkAction? _pendingAction;
  int _requestCounter = 0;

  @override
  void initState() {
    super.initState();
    _widgetClickSub = HomeWidget.widgetClicked.listen((uri) {
      if (uri != null && mounted) _handleUri(uri);
    });
    HomeWidget.initiallyLaunchedFromHomeWidget().then((uri) {
      if (uri != null && mounted) _handleUri(uri);
    });
  }

  @override
  void dispose() {
    _widgetClickSub?.cancel();
    super.dispose();
  }

  void _handleUri(Uri uri) {
    final action = parseDeepLink(uri, ++_requestCounter);
    if (action == null) return;
    setState(() => _pendingAction = action);
  }

  static DeepLinkAction? parseDeepLink(Uri uri, int requestId) {
    switch (uri.host) {
      case 'quick_log':
        final duration = int.tryParse(uri.queryParameters['duration'] ?? '');
        return QuickLogDeepLinkAction(
          requestId,
          title: uri.queryParameters['title'],
          category: uri.queryParameters['category'],
          durationMinutes: duration,
        );
      case 'tab':
        final index = int.tryParse(uri.queryParameters['index'] ?? '');
        if (index == null) return null;
        return SwitchTabAction(requestId, index.clamp(0, 3));
      case 'home':
        return SwitchTabAction(requestId, 0);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboardingDone =
        context.select<UserProvider, bool>((p) => p.user.onboardingDone);
    return onboardingDone
        ? MainShell(deepLinkAction: _pendingAction)
        : const OnboardingScreen();
  }
}
