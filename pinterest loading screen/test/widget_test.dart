import 'package:flutter_test/flutter_test.dart';
import 'package:pinterest_loading_screen/main.dart';

void main() {
  testWidgets('Pinterest loading screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PinterestApp());
    await tester.pump();
  });
}
