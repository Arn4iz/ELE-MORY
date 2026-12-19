import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/learn.dart';

void main() {
  for (final size in [
    const Size(480, 320),
    const Size(740, 320),
    const Size(844, 390),
    const Size(960, 540),
  ]) {
    testWidgets('Learn fills $size with every element visible', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      rootBundle.clear();
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const LearnScreen(),
        ),
      );
      await tester.pumpAndSettle();
      Finder keyed(String key) => find.byKey(ValueKey(key));
      final screen = tester.getRect(keyed('learn-artboard'));
      expect(screen.size.width, closeTo(size.width, 0.01));
      expect(screen.size.height, closeTo(size.height, 0.01));
      final table = tester.getRect(keyed('periodic-table'));
      final details = tester.getRect(keyed('learn-details-card'));
      expect(table.overlaps(details), isFalse);
      expect(screen.contains(details.topLeft), isTrue);
      expect(screen.contains(details.bottomRight), isTrue);
      expect(find.byType(Scrollable), findsNothing);
      for (var number = 1; number <= 118; number++) {
        final element = keyed('element-$number');
        final rect = tester.getRect(element);
        expect(rect.width, closeTo(rect.height, 0.01));
        expect(table.contains(rect.topLeft), isTrue);
        expect(table.contains(rect.bottomRight), isTrue);
        expect(element.hitTestable(), findsOneWidget);
      }
      for (var index = 0; index < 10; index++) {
        final label = tester.getRect(keyed('legend-label-$index'));
        expect(label.top, greaterThan(table.bottom));
        expect(screen.contains(label.bottomRight), isTrue);
        expect(label.overlaps(details), isFalse);
      }
      for (final number in [1, 59, 91, 104, 110, 118]) {
        await tester.tap(keyed('element-$number'));
        await tester.pumpAndSettle();
        final name = tester.getRect(keyed('element-name'));
        final audio = tester.getRect(keyed('element-audio-button'));
        final facts = tester.getRect(keyed('element-facts'));
        expect(name.overlaps(audio), isFalse);
        expect(details.contains(name.topLeft), isTrue);
        expect(details.contains(name.bottomRight), isTrue);
        expect(details.contains(facts.topLeft), isTrue);
        expect(details.contains(facts.bottomRight), isTrue);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
