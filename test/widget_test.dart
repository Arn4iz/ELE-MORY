import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/main.dart';
import 'package:myapp/simulate.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'account_test_helper.dart';

void main() {
  testWidgets('Learn opens the interactive periodic table', (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ElemoryApp());
    expect(find.text('ENTERING ELEMORY'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register a student account'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(4));
    await tester.enterText(find.byType(TextFormField).at(0), 'Alex');
    await tester.enterText(find.byType(TextFormField).at(2), 'Smith');
    await tester.enterText(find.byType(TextFormField).at(3), '13');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await submitCredentials(tester, register: true);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Learn'), findsOneWidget);
    expect(find.bySemanticsLabel('Explore'), findsOneWidget);
    expect(find.bySemanticsLabel('Simulate'), findsOneWidget);
    expect(find.bySemanticsLabel('Play'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Learn'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('learn-artboard')), findsOneWidget);
    expect(find.bySemanticsLabel('Element sound'), findsNothing);
    final backgroundFinder = find.byKey(const ValueKey('learn-background'));
    expect(tester.getRect(backgroundFinder).size, const Size(960, 540));
    expect(tester.widget<Image>(backgroundFinder).fit, BoxFit.cover);
    expect(find.byKey(const ValueKey('periodic-table')), findsOneWidget);
    expect(find.text('Oxygen'), findsOneWidget);
    expect(find.bySemanticsLabel('Play Oxygen pronunciation'), findsOneWidget);
    expect(
      tester
          .widget<InkWell>(find.byKey(const ValueKey('element-audio-button')))
          .onTap,
      isNotNull,
    );
    expect(
      (await rootBundle.load('assets/audio/oxygen.mp3')).lengthInBytes,
      greaterThan(0),
    );
    expect(find.byKey(const ValueKey('element-118')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('periodic-table')),
        matching: find.byType(Tooltip),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('element-6')));
    await tester.pumpAndSettle();
    expect(find.text('Carbon'), findsOneWidget);
    expect(find.bySemanticsLabel('Play Carbon pronunciation'), findsOneWidget);
    expect(find.text('12.011'), findsOneWidget);

    tester.view.physicalSize = const Size(630, 445);
    await tester.pump();

    final screen = tester.getRect(find.byKey(const ValueKey('learn-artboard')));
    expect(tester.getRect(backgroundFinder).size, const Size(630, 445));
    final table = tester.getRect(find.byKey(const ValueKey('periodic-table')));
    final details = tester.getRect(
      find.byKey(const ValueKey('learn-details-card')),
    );
    expect(screen.size, const Size(630, 445));
    expect(screen.contains(table.topLeft), isTrue);
    expect(screen.contains(table.bottomRight), isTrue);
    expect(screen.contains(details.topLeft), isTrue);
    expect(screen.contains(details.bottomRight), isTrue);

    for (var index = 0; index < 10; index++) {
      final dot = tester.getRect(find.byKey(ValueKey('legend-dot-$index')));
      final label = tester.getRect(find.byKey(ValueKey('legend-label-$index')));
      expect((dot.center.dy - label.center.dy).abs(), lessThan(0.5));
    }

    for (final entry in <(int, String)>[
      (59, 'Praseodymium'),
      (91, 'Protactinium'),
      (104, 'Rutherfordium'),
      (110, 'Darmstadtium'),
      (118, 'Oganesson'),
    ]) {
      await tester.tap(find.byKey(ValueKey('element-${entry.$1}')));
      await tester.pumpAndSettle();
      final nameWidget = tester.widget<Text>(
        find.byKey(const ValueKey('element-name')),
      );
      expect(nameWidget.semanticsLabel, entry.$2);
      expect(nameWidget.data?.replaceAll('\n', ''), entry.$2);
      final name = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byKey(const ValueKey('element-name')),
          matching: find.byType(RichText),
        ),
      );
      expect(name.didExceedMaxLines, isFalse);
      final facts = tester.getRect(find.byKey(const ValueKey('element-facts')));
      expect(facts.bottom, lessThan(details.bottom - 8));
    }
    expect(tester.takeException(), isNull);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Simulate'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('simulate-artboard')), findsOneWidget);
    expect(find.text('SIMULATE'), findsOneWidget);
  });

  testWidgets('Simulate places elements and resets the table', (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final elementsJson = jsonEncode([
      for (var number = 1; number <= 118; number++)
        {
          'number': number,
          'symbol': switch (number) {
            11 => 'Na',
            17 => 'Cl',
            26 => 'Fe',
            79 => 'Au',
            _ => 'E$number',
          },
          'name': 'Element $number',
          'category': 'Nonmetal',
        },
    ]);
    final soundRequests = <String>[];
    expect(
      (await rootBundle.load('assets/audio/success.MP3')).lengthInBytes,
      greaterThan(0),
    );
    expect(
      (await rootBundle.load('assets/audio/wrong.MP3')).lengthInBytes,
      greaterThan(0),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SimulateScreen(
          elementsJson: elementsJson,
          soundPlayer: (fileName) async => soundRequests.add(fileName),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('simulate-card-11'));
    final target = find.byKey(const ValueKey('simulate-target-11'));
    expect(card, findsOneWidget);
    expect(target, findsOneWidget);
    for (final number in [11, 17, 26, 79]) {
      final elementCard = find.byKey(ValueKey('simulate-card-$number'));
      expect(elementCard, findsOneWidget);
      expect(
        find.descendant(of: elementCard, matching: find.text('$number')),
        findsNothing,
      );
      final hint = find.byKey(ValueKey('simulate-hint-$number'));
      expect(hint, findsOneWidget);
      final decoration =
          tester.widget<Container>(hint).decoration as BoxDecoration;
      expect((decoration.border! as Border).top.color, const Color(0xFF24CEFF));
      expect(decoration.gradient, isNotNull);
      expect(decoration.boxShadow, isNotEmpty);
      expect(
        find.descendant(of: hint, matching: find.text('$number')),
        findsOneWidget,
      );
      final hintRect = tester.getRect(hint);
      expect(hintRect.height / hintRect.width, greaterThan(0.57));
    }
    expect(find.byType(DragTarget<int>), findsNWidgets(118));
    expect(find.byKey(const ValueKey('simulate-slot-0-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('simulate-slot-0-1')), findsNothing);
    expect(find.byKey(const ValueKey('simulate-slot-7-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('simulate-slot-7-1')), findsNothing);
    final mainRow = tester.getRect(
      find.byKey(const ValueKey('simulate-slot-6-0')),
    );
    final detachedRow = tester.getRect(
      find.byKey(const ValueKey('simulate-slot-7-2')),
    );
    expect(detachedRow.top - mainRow.bottom, greaterThan(5));

    Future<void> drop(int elementNumber, int targetNumber) async {
      final source = tester.getCenter(
        find.byKey(ValueKey('simulate-card-$elementNumber')),
      );
      final destination = tester.getCenter(
        find.byKey(ValueKey('simulate-target-$targetNumber')),
      );
      await tester.dragFrom(source, destination - source);
      await tester.pumpAndSettle();
    }

    await drop(11, 17);
    expect(soundRequests, isEmpty);
    expect(find.byKey(const ValueKey('simulate-placed-11')), findsNothing);
    expect(card, findsOneWidget);
    expect(find.byKey(const ValueKey('simulate-hint-11')), findsOneWidget);

    final adjacent = tester.getRect(
      find.byKey(const ValueKey('simulate-slot-2-1')),
    );
    final adjacentDrag = await tester.startGesture(tester.getCenter(card));
    await adjacentDrag.moveBy(const Offset(0, 25));
    await tester.pump();
    await adjacentDrag.moveTo(Offset(adjacent.left + 2, adjacent.center.dy));
    await tester.pump();
    await adjacentDrag.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('simulate-placed-11')), findsNothing);

    final source = tester.getCenter(card);
    final targetRect = tester.getRect(target);
    final nearTarget = Offset(targetRect.left - 5, targetRect.center.dy);
    final gesture = await tester.startGesture(source);
    await gesture.moveTo(source + const Offset(0, 25));
    await tester.pump();
    await gesture.moveTo(nearTarget);
    await tester.pump();
    final glowingHint = tester.widget<Container>(
      find.byKey(const ValueKey('simulate-hint-11')),
    );
    expect(
      ((glowingHint.decoration as BoxDecoration).border! as Border).top.color,
      const Color(0xFFB5F8FF),
    );
    await gesture.up();
    await tester.pump();
    expect(find.byKey(const ValueKey('simulate-flight-11')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('simulate-flight-11')), findsNothing);
    expect(find.byKey(const ValueKey('simulate-placed-11')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('simulate-source-placed-11')),
      findsOneWidget,
    );
    expect(card, findsNothing);

    await drop(17, 17);
    await drop(26, 26);
    await drop(79, 79);
    expect(soundRequests, ['success.MP3']);
    expect(find.byKey(const ValueKey('simulate-placed-11')), findsOneWidget);
    expect(find.byKey(const ValueKey('simulate-hint-11')), findsNothing);
    expect(card, findsNothing);
    expect(find.byKey(const ValueKey('simulate-card-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('simulate-target-1')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('simulate-progress'))).data,
      contains('4/118'),
    );

    await tester.tap(find.byKey(const ValueKey('simulate-reset')));
    await tester.pumpAndSettle();
    expect(soundRequests, ['success.MP3']);
    expect(card, findsOneWidget);
    expect(find.byKey(const ValueKey('simulate-placed-11')), findsNothing);
    expect(find.byKey(const ValueKey('simulate-hint-11')), findsOneWidget);

    tester.view.physicalSize = const Size(480, 320);
    await tester.pumpAndSettle();
    final smallSource = tester.getCenter(card);
    final wrongTarget = tester.getCenter(
      find.byKey(const ValueKey('simulate-target-17')),
    );
    final missedDrag = await tester.startGesture(smallSource);
    await missedDrag.moveTo(smallSource + const Offset(0, 25));
    await tester.pump();
    await missedDrag.moveTo(wrongTarget);
    await tester.pump();
    await missedDrag.up();
    await tester.pump();
    expect(find.byKey(const ValueKey('simulate-flight-11')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(card, findsOneWidget);
    expect(find.byKey(const ValueKey('simulate-placed-11')), findsNothing);

    final smallTarget = tester.getRect(
      find.byKey(const ValueKey('simulate-target-11')),
    );
    final smallDrag = await tester.startGesture(tester.getCenter(card));
    await smallDrag.moveBy(const Offset(0, 25));
    await tester.pump();
    await smallDrag.moveTo(Offset(smallTarget.left - 3, smallTarget.center.dy));
    await tester.pump();
    await smallDrag.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('simulate-placed-11')), findsOneWidget);

    final mouseDrag = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('simulate-card-17'))),
      kind: PointerDeviceKind.mouse,
    );
    await mouseDrag.moveBy(const Offset(0, 25));
    await tester.pump();
    await mouseDrag.moveTo(
      tester.getCenter(find.byKey(const ValueKey('simulate-target-17'))),
    );
    await tester.pump();
    await mouseDrag.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('simulate-placed-17')), findsOneWidget);
    expect(soundRequests, ['success.MP3']);
    expect(tester.takeException(), isNull);
  });
}
