import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cymatics_lab/main.dart';

void main() {
  testWidgets('cymatics lab renders views, input and effects', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CymaticsApp());

    expect(find.text('Cymatics Lab'), findsOneWidget);
    expect(find.text('440 Hz'), findsNWidgets(3)); // readout + input + chip
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.byTooltip('Play tone'), findsOneWidget);
    expect(find.byTooltip('Listen to mic'), findsOneWidget);
    expect(find.byTooltip('Export PNG'), findsOneWidget);

    await tester.tap(find.text('3D'));
    await tester.pump();
    expect(find.textContaining('3D ·'), findsOneWidget);

    await tester.tap(find.text('4D'));
    await tester.pump();
    expect(find.textContaining('4D ·'), findsOneWidget);

    await tester.tap(find.text('Effects'));
    await tester.pump();
    expect(find.textContaining('Effects at'), findsOneWidget);
    expect(find.textContaining('Water'), findsWidgets);
  });
}
