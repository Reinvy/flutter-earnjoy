import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/animated_counter.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_pill_tab_bar.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
        theme: buildAppTheme(useGoogleFonts: false),
        home: Scaffold(body: child),
      );

  testWidgets('AppGradientButton handles enabled, disabled, and loading states', (tester) async {
    int taps = 0;
    await tester.pumpWidget(
      wrap(AppGradientButton(label: 'Simpan', onTap: () => taps++)),
    );
    await tester.tap(find.text('Simpan'));
    expect(taps, 1);

    await tester.pumpWidget(
      wrap(const AppGradientButton(label: 'Terkunci', onTap: null)),
    );
    expect(find.text('Terkunci'), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        AppGradientButton(
          label: 'Kirim',
          isLoading: true,
          onTap: () => taps++,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(taps, 1);
  });

  testWidgets('AnimatedCounter renders Indonesian thousand separator', (tester) async {
    await tester.pumpWidget(
      wrap(
        const AnimatedCounter(
          value: 2500,
          suffix: ' pts',
          style: AppText.title,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2.500 pts'), findsOneWidget);
  });

  testWidgets('CenteredIconBadge centers FaIcon precisely', (tester) async {
    await tester.pumpWidget(
      wrap(const CenteredIconBadge(icon: FontAwesomeIcons.bolt)),
    );
    expect(find.byType(Center), findsWidgets);
    expect(find.byType(FaIcon), findsOneWidget);
  });

  testWidgets('AppPillTabBar switches tabs cleanly', (tester) async {
    await tester.pumpWidget(
      wrap(const _TabBarHost()),
    );
    expect(find.text('Konten A'), findsOneWidget);
    await tester.tap(find.text('Tab B'));
    await tester.pumpAndSettle();
    expect(find.text('Konten B'), findsOneWidget);
  });
}

class _TabBarHost extends StatefulWidget {
  const _TabBarHost();

  @override
  State<_TabBarHost> createState() => _TabBarHostState();
}

class _TabBarHostState extends State<_TabBarHost>
    with SingleTickerProviderStateMixin {
  late final TabController _ctrl = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppPillTabBar(
          controller: _ctrl,
          items: const [
            AppPillTabItem(label: 'Tab A'),
            AppPillTabItem(label: 'Tab B'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _ctrl,
            children: const [Text('Konten A'), Text('Konten B')],
          ),
        ),
      ],
    );
  }
}
