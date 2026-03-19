import 'package:flutter_test/flutter_test.dart';
import 'package:neon_sequence/main.dart';

void main() {
  testWidgets('App starts and shows home page', (WidgetTester tester) async {
    await tester.pumpWidget(const NeonSequenceApp());
    expect(find.text('NEON\nSEQUENCE'), findsOneWidget);
    expect(find.text('START MISSION'), findsOneWidget);
  });
}
