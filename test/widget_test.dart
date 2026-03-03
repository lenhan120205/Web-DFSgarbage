import 'package:flutter_test/flutter_test.dart';
import 'package:bsl_flutter/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BSLApp());
    expect(find.text('Smart BSFL'), findsOneWidget);
  });
}
