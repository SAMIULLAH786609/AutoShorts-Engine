import 'package:flutter_test/flutter_test.dart';
import 'package:autoshorts_app/main.dart';

void main() {
  testWidgets('Welcome screen opens login', (tester) async {
    await tester.pumpWidget(const AutoShortsApp());
    expect(find.textContaining('Turn Live Trends into'), findsOneWidget);
    await tester.tap(find.text('Get Started Free  →'));
    await tester.pump();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
  });
}
