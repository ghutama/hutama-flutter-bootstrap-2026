import 'package:flutter_test/flutter_test.dart';

import 'package:hutama_bootstrap/main.dart';

void main() {
  testWidgets('Sakura Kitchen home screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const SakuraKitchenApp());

    expect(find.text('Japanese Fine Dining'), findsOneWidget);
    expect(find.text('Salmon Nigiri'), findsOneWidget);
  });
}
