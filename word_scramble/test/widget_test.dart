import 'package:flutter_test/flutter_test.dart';
import 'package:word_scramble/main.dart';

void main() {
  testWidgets('WordScrambleApp starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const WordScrambleApp());
    expect(find.text('Word\nScramble'), findsOneWidget);
    expect(find.text('START MISSION'), findsOneWidget);
  });
}
