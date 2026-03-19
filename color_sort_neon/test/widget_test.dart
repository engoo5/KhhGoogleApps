import 'package:flutter_test/flutter_test.dart';
import 'package:color_sort_neon/main.dart';

void main() {
  testWidgets('App starts and shows home page', (WidgetTester tester) async {
    await tester.pumpWidget(const ColorSortNeonApp());
    expect(find.text('COLOR SORT'), findsOneWidget);
    expect(find.text('START MISSION'), findsOneWidget);
  });
}
