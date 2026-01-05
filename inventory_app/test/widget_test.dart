// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:inventory_app/src/app.dart';
import 'package:inventory_app/src/inventory/memory_inventory_repository.dart';

void main() {
  testWidgets('App shows inventory page', (WidgetTester tester) async {
    await tester.pumpWidget(
      InventoryApp(
        repository: MemoryInventoryRepository(),
        usingFirebase: false,
      ),
    );

    expect(find.text('재고 관리'), findsOneWidget);
  });
}
