import 'package:flutter_test/flutter_test.dart';
import 'package:accugold_egypt/main.dart';

void main() {
  testWidgets('AccuGold preload screen renders AccuDesign branding',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AccuGoldApp());
    expect(find.textContaining('أكيو ديزاين'), findsOneWidget);
  });
}
