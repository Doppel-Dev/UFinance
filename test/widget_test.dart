import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ufinance/main.dart';

void main() {
  testWidgets('UFinance App boots properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: UFinanceApp(),
      ),
    );
    expect(find.text('UFinance'), findsOneWidget);
  });
}
