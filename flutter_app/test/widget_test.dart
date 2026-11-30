import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate_ai/main.dart';
import 'package:healthmate_ai/theme/app_theme.dart';
import 'package:healthmate_ai/widgets/risk_gauge.dart';
import 'package:healthmate_ai/widgets/segmented_tabs.dart';
import 'package:healthmate_ai/widgets/state_views.dart';

void main() {
  testWidgets('HealthMateApp renders short nav labels and medical disclaimer',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HealthMateApp());
    await tester.pumpAndSettle();

    expect(find.text('HealthMate AI'), findsWidgets);
    expect(find.text('Models'), findsOneWidget);
    expect(find.textContaining('This is not a medical diagnosis'), findsWidgets);
  });

  testWidgets('RiskGauge renders score, icon, and label at 1.5x text scale',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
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
    await tester.pumpAndSettle();
    expect(find.text('42.5%'), findsOneWidget);
    expect(find.text('Moderate Risk'), findsOneWidget);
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
}
