import 'package:flutter_test/flutter_test.dart';
import 'package:superlist_splash_screen/main.dart';

void main() {
  testWidgets('Superlist splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SuperlistApp());
    await tester.pump();
  });
}
