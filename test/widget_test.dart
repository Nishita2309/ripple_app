import 'package:flutter_test/flutter_test.dart';
import 'package:ripple_app/main.dart';

void main() {
  testWidgets('App builds successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const RippleApp());
    expect(find.byType(RippleApp), findsOneWidget);
  });
}
