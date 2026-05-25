import 'package:flutter_test/flutter_test.dart';
import 'package:spotify_splash_screen/main.dart';

void main() {
  testWidgets('Spotify splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SpotifyApp());
    await tester.pump();
  });
}
