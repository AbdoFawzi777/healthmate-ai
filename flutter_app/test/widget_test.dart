import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate_ai/main.dart';

void main() {
  testWidgets('HealthMateApp renders and displays medical disclaimer', (WidgetTester tester) async {
    await tester.pumpWidget(const HealthMateApp());
    await tester.pumpAndSettle();

    // Verify app title and disclaimer are rendered
    expect(find.text('HealthMate AI'), findsWidgets);
    expect(find.textContaining('This is not a medical diagnosis'), findsWidgets);
  });
}
