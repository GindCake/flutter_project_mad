import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project_mad/main.dart';

void main() {
  testWidgets('App starts smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Initialization is handled via main(), but for tests we pass isFirebaseReady.
    await tester.pumpWidget(const MyApp(isFirebaseReady: true));

    // Verify that the app widget is present.
    expect(find.byType(MyApp), findsOneWidget);
  });
}
