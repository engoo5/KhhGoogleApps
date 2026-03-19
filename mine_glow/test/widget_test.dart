import 'package:flutter_test/flutter_test.dart';
import 'package:mine_glow/main.dart';

void main() {
  testWidgets('App starts and shows home page', (WidgetTester tester) async {
    await tester.pumpWidget(const MineGlowApp());
    expect(find.text('MINE GLOW'), findsOneWidget);
    expect(find.text('EASY'), findsOneWidget);
  });
}
