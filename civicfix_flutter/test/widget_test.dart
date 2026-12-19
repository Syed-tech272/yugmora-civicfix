// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility that Flutter provides. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:civicfix/screens/citizen_report_screen.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the citizen report form and validates its description', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: CitizenReportScreen()));

    expect(find.text('Use my location'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);

    await tester.ensureVisible(find.text('Report'));
    await tester.tap(find.text('Report'));
    await tester.pump();

    expect(
      find.text('Please describe the problem before reporting it.'),
      findsOneWidget,
    );
  });
}
