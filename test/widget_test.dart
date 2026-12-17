import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offlinesync/screens/log_visit.dart';

void main() {
  testWidgets('validates required fields and saves trimmed values', (
    tester,
  ) async {
    List<String>? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: LogVisit((s, o, n, photo) async {
          saved = [s, o, n];
        }),
      ),
    );
    await tester.tap(find.text('Save visit'));
    await tester.pump();
    expect(find.text('Enter a shop name'), findsOneWidget);
    expect(find.text('Choose an outcome'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, ' Market ');
    await tester.tap(find.text('Outcome'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No order').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, ' Return ');
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(saved, ['Market', 'No order', 'Return']);
  });
}
