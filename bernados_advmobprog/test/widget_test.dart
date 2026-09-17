

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bernados_advmobprog/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BernadosAdvMobProg());

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('Settings screen shows the theme toggle', (WidgetTester tester) async {
    await tester.pumpWidget(const BernadosAdvMobProg());

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    expect(find.text('Toggle the theme using the switch below:'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
    expect(find.text('You have pushed the button this many times:'), findsNothing);
  });
}