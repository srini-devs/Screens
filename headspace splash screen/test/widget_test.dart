import 'package:flutter_test/flutter_test.dart';
import 'package:breathing_splash_screen/main.dart';

void main() {
  testWidgets('Breathing splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BreathingApp());
    await tester.pump();
  });
}
