import 'package:flutter_test/flutter_test.dart';
import 'package:netflix_splash_screen/main.dart';

void main() {
  testWidgets('NetflixSplashApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(const NetflixSplashApp());
    expect(find.byType(NetflixSplashApp), findsOneWidget);
  });
}
