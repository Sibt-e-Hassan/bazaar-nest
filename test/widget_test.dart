import 'package:flutter_test/flutter_test.dart';
import 'package:shop_pandaa/app.dart';

void main() {
  testWidgets('Sign in screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ShoppandaApp());
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Shop Panda'), findsOneWidget);
  });
}
