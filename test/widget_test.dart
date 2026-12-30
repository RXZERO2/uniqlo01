import 'package:flutter_test/flutter_test.dart';
import 'package:uniqlo01/main.dart';
import 'package:uniqlo01/models/uniqlo_product.dart';

void main() {
  testWidgets('Uniqlo Demo App renders English-only 20-item ListView and completes payment flow', (
    WidgetTester tester,
  ) async {
    expect(UniqloProduct.samples.length, 20);

    await tester.pumpWidget(const UniqloApp());
    await tester.pump();

    expect(find.text('UNIQLO'), findsOneWidget);
    expect(find.text('SHOWING 20 OF 20 ITEMS'), findsOneWidget);
    expect(
      find.textContaining('DEMO WEBSITE ONLY'),
      findsOneWidget,
    );

    // Quick-add first item from the ListView
    await tester.tap(find.text('ADD').first);
    await tester.pump();

    // Floating English checkout bar appears
    expect(find.text('PROCEED TO CHECKOUT'), findsOneWidget);

    // Open Checkout & Payment screen
    await tester.tap(find.text('PROCEED TO CHECKOUT'));
    await tester.pumpAndSettle();

    expect(find.text('PAYMENT METHOD'), findsOneWidget);
    expect(find.text('UNIQLO DEMO STORE (SAMPLE ONLY)'), findsOneWidget);

    // Submit payment and verify digital receipt dialog
    await tester.tap(find.textContaining('CONFIRM & PAY'));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    expect(find.text('PAYMENT SUCCESSFUL'), findsOneWidget);
  });
}
