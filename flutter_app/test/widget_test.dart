import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate_ai/config/app_config.dart';
import 'package:healthmate_ai/main.dart';
import 'package:healthmate_ai/theme/app_theme.dart';
import 'package:healthmate_ai/widgets/floating_nav_bar.dart';
import 'package:healthmate_ai/widgets/info_banner.dart';
import 'package:healthmate_ai/widgets/risk_gauge.dart';
import 'package:healthmate_ai/widgets/segmented_tabs.dart';
import 'package:healthmate_ai/widgets/state_views.dart';
import 'package:healthmate_ai/widgets/status_dot.dart';
import 'package:healthmate_ai/widgets/v3_icons.dart';
import 'package:healthmate_ai/widgets/waffle_grid.dart';

void main() {
  testWidgets('HealthMateApp renders v3 nav labels and disclaimer',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HealthMateApp());
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Models'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(
      find.textContaining('Educational estimates, not a diagnosis'),
      findsWidgets,
    );
  });

  testWidgets('RiskGauge renders score and category pill at 1.5x text scale',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: const Scaffold(
            body: Center(
              child: RiskGauge(
                riskScore: 42.5,
                riskLevel: 'Medium',
                riskLevelLabel: 'Moderate Risk',
                scoreCaption: 'Risk Score',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1800));
    expect(find.text('42.5%'), findsOneWidget);
    expect(find.textContaining('Moderate Risk'), findsOneWidget);
  });

  testWidgets('SegmentedTabs switches selection cleanly',
      (WidgetTester tester) async {
    String selected = 'a';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SegmentedTabs<String>(
              selected: selected,
              onChanged: (v) => setState(() => selected = v),
              items: const [
                SegmentedTabItem(value: 'a', label: 'Diabetes'),
                SegmentedTabItem(value: 'b', label: 'Heart'),
                SegmentedTabItem(value: 'c', label: 'Sleep'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sleep'));
    await tester.pumpAndSettle();
    expect(selected, equals('c'));
  });

  testWidgets('ErrorState hides technical details behind expandable toggle',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ErrorState(
            title: 'Connection Problem',
            message: "Can't reach the server.",
            technicalDetails: 'SocketException: Connection refused',
            retryLabel: 'Retry',
            onRetry: () {},
          ),
        ),
      ),
    );
    expect(find.text('SocketException: Connection refused'), findsNothing);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('SocketException: Connection refused'), findsOneWidget);
  });

  testWidgets('WaffleGrid and FloatingNavBar render without overflow',
      (WidgetTester tester) async {
    int tab = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: const Center(
            child: SizedBox(
              width: 240,
              child: WaffleGrid(
                filledCount: 81,
                activeColor: Color(0xFF6FD8C0),
                semanticLabel: '81 of 100',
              ),
            ),
          ),
          bottomNavigationBar: FloatingNavBar(
            currentIndex: tab,
            onTap: (i) => tab = i,
            items: const [
              FloatingNavItem(icon: V3IconType.navHome, label: 'Home'),
              FloatingNavItem(icon: V3IconType.navModels, label: 'Models'),
              FloatingNavItem(icon: V3IconType.navHistory, label: 'History'),
              FloatingNavItem(icon: V3IconType.navSettings, label: 'Settings'),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WaffleGrid), findsOneWidget);
    await tester.tap(find.text('History'));
    expect(tab, equals(2));
  });

  testWidgets('AppConfig defaultBaseUrl and waking state render at 1.5x scale',
      (WidgetTester tester) async {
    expect(AppConfig.defaultBaseUrl, isNotEmpty);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusDot(isOnline: false, isWaking: true, label: 'Waking'),
                  SizedBox(height: 12),
                  InfoBanner(
                    variant: InfoBannerVariant.peach,
                    title: 'Waking up the server...',
                    subtitle:
                        'Waking up the server, this can take up to a minute...',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Waking'), findsOneWidget);
    expect(
      find.text('Waking up the server, this can take up to a minute...'),
      findsOneWidget,
    );
  });
}
