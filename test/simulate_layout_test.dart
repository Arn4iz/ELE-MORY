import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/simulate.dart';

void main() {
  for (final size in [
    const Size(480, 320),
    const Size(740, 320),
    const Size(844, 390),
    const Size(960, 540),
    const Size(1024, 600),
  ]) {
    testWidgets('simulation fills $size and preserves placement controls', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final sounds = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.2)),
            child: child!,
          ),
          home: SimulateScreen(
            elementsJson: jsonEncode([
              for (var number = 1; number <= 118; number++)
                {
                  'number': number,
                  'symbol': 'E$number',
                  'name': 'Element $number',
                  'category': 'Nonmetal',
                },
            ]),
            soundPlayer: (name) async => sounds.add(name),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Finder keyed(String key) => find.byKey(ValueKey(key));
      final artboard = tester.getRect(keyed('simulate-artboard'));
      expect(artboard.size.width, closeTo(size.width, 0.01));
      expect(artboard.size.height, closeTo(size.height, 0.01));
      final table = tester.getRect(keyed('simulate-table'));
      expect(table.width, greaterThan(size.width * 0.9));
      expect(table.height, greaterThan(size.height * 0.65));
      final reset = tester.getRect(keyed('simulate-reset'));
      expect(reset.top, greaterThan(table.bottom));
      expect(reset.bottom, lessThanOrEqualTo(size.height));
      for (final number in [11, 17, 26, 79]) {
        final card = tester.getRect(keyed('simulate-card-$number'));
        expect(card.width, closeTo(card.height, 0.01));
        expect(card.height, greaterThan(size.height * 0.16));
        expect(table.contains(card.topLeft), isTrue);
        expect(table.contains(card.bottomRight), isTrue);
        expect(artboard.contains(card.topLeft), isTrue);
        expect(artboard.contains(card.bottomRight), isTrue);
      }
      final slots = find.byType(DragTarget<int>);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.byType(Scrollable), findsNothing);
      expect(slots, findsNWidgets(118));
      final slotSize = tester.getRect(slots.first).size;
      expect(slotSize.height, greaterThan(size.height * 0.05));
      for (final slot in slots.evaluate()) {
        final rect = tester.getRect(find.byWidget(slot.widget));
        expect(rect.width, closeTo(rect.height, 0.01));
        expect(rect.size.width, closeTo(slotSize.width, 0.01));
        expect(rect.left, greaterThan(table.left));
        expect(rect.right, lessThan(table.right));
        expect(table.contains(rect.topLeft), isTrue);
        expect(table.contains(rect.bottomRight), isTrue);
        expect(find.byWidget(slot.widget).hitTestable(), findsOneWidget);
        for (final number in [11, 17, 26, 79]) {
          final card = tester.getRect(keyed('simulate-card-$number'));
          expect(rect.overlaps(card), isFalse);
        }
      }
      final first = tester.getRect(keyed('simulate-slot-0-0'));
      final below = tester.getRect(keyed('simulate-slot-1-0'));
      final beside = tester.getRect(keyed('simulate-slot-1-1'));
      expect(below.top, closeTo(beside.top, 0.01));
      expect(first.left, closeTo(below.left, 0.01));
      expect(
        below.top - first.bottom,
        closeTo(beside.left - below.right, 0.01),
      );

      // Even the lower rows are visible and reachable without scrolling.
      expect(slots.last.hitTestable(), findsOneWidget);

      // Exercise transformed drag coordinates as well as tap placement.
      final source = tester.getCenter(keyed('simulate-card-11'));
      final target = tester.getCenter(keyed('simulate-target-11'));
      await tester.dragFrom(source, target - source);
      await tester.pumpAndSettle();
      expect(keyed('simulate-placed-11'), findsOneWidget);
      for (final number in [17, 26, 79]) {
        await tester.tap(keyed('simulate-card-$number'));
        await tester.pump();
        await tester.tap(keyed('simulate-target-$number'));
        await tester.pumpAndSettle();
      }
      expect(sounds, ['success.MP3']);
      expect(keyed('simulate-card-1'), findsOneWidget);

      for (final pair in [
        [1, 2],
        [2, 1],
        [3, 3],
        [4, 4],
      ]) {
        await tester.tap(keyed('simulate-card-${pair[0]}'));
        await tester.pump();
        await tester.tap(keyed('simulate-target-${pair[1]}'));
        await tester.pumpAndSettle();
      }
      expect(sounds, ['success.MP3', 'wrong.MP3']);
      expect(keyed('simulate-placed-11'), findsOneWidget);
      expect(keyed('simulate-card-1'), findsOneWidget);
      expect(
        tester.widget<Text>(keyed('simulate-progress')).data,
        contains('4/118'),
      );

      await tester.tap(keyed('simulate-reset'));
      await tester.pumpAndSettle();
      expect(keyed('simulate-card-11'), findsOneWidget);
      expect(keyed('simulate-placed-11'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
