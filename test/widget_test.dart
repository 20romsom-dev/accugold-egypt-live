import 'package:flutter_test/flutter_test.dart';
import 'package:accugold_egypt/main.dart';

void main() {
  testWidgets('AccuGold clean preload screen renders AccuDesign credit',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AccuGoldApp());
    expect(find.textContaining('أكيو ديزاين'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
