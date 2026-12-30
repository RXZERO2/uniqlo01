import 'package:flutter_test/flutter_test.dart';
import 'package:uniqlo01/main.dart';
import 'package:uniqlo01/models/uniqlo_product.dart';

void main() {
  testWidgets('Uniqlo App renders ListView with 20 product items', (
    WidgetTester tester,
  ) async {
    expect(UniqloProduct.samples.length, 20);

    await tester.pumpWidget(const UniqloApp());
    await tester.pump();

    expect(find.text('UNIQLO'), findsOneWidget);
    expect(find.text('SHOWING 20 OF 20 ITEMS'), findsOneWidget);
    expect(
      find.text('AIRism Cotton Oversized Crew Neck Half-Sleeve T-Shirt'),
      findsOneWidget,
    );
  });
}
