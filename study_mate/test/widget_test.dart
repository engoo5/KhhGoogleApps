import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/main.dart';

void main() {
  testWidgets('StudyMateApp starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const StudyMateApp());
    expect(find.text('Study\nMate'), findsOneWidget);
    expect(find.text('START MISSION'), findsOneWidget);
  });
}
