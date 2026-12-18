import 'package:flutter_test/flutter_test.dart';
import 'package:bank_application_1/main.dart';

void main() {
  testWidgets('SmartBank app test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SmartBankApp());

    expect(find.byType(SmartBankApp), findsOneWidget);
  });
}