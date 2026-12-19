import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/homescreen.dart';

Future<void> submitCredentials(
  WidgetTester tester, {
  bool register = false,
}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'alex.smith');
  await tester.enterText(fields.at(1), 'school-password');
  final submit = find.text(register ? 'Create account' : 'Log in');
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  // Password verification runs on a real isolate outside the fake test clock.
  final timeout = Stopwatch()..start();
  while (find.byType(HomeScreen).evaluate().isEmpty &&
      timeout.elapsed.inSeconds < 15) {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
  }
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.byType(HomeScreen), findsOneWidget);
}
