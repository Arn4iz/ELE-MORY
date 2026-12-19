import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/explore.dart';
import 'package:myapp/element_tile.dart';
import 'package:myapp/learn.dart';
import 'package:myapp/homescreen.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));

Future<void> openExplore(
  WidgetTester tester, {
  Size size = const Size(844, 390),
  Future<void> Function(String)? play,
}) async {
  rootBundle.clear();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: ExploreScreen(soundPlayer: play ?? (_) async {}),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Home Explore button opens the interactive screen and returns', (
    tester,
  ) async {
    rootBundle.clear();
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(studentName: 'Alex')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Explore'));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);
    expect(keyed('explore-element-118'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ExploreScreen), findsNothing);
  });

  testWidgets('selected elements open their own details and pronunciation', (
    tester,
  ) async {
    final played = <String>[];
    await openExplore(tester, play: (name) async => played.add(name));
    for (final entry in <(int, String, String)>[
      (1, 'Hydrogen', 'hydrogen.mp3'),
      (8, 'Oxygen', 'oxygen.mp3'),
      (26, 'Iron', 'Iron.mp3'),
      (59, 'Praseodymium', 'Praseodymium.mp3'),
      (118, 'Oganesson', 'Oganesson.mp3'),
    ]) {
      await tester.tap(keyed('explore-element-${entry.$1}'));
      await tester.pumpAndSettle();
      expect(keyed('explore-name-${entry.$1}'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Play ${entry.$2} pronunciation'));
      await tester.pumpAndSettle();
      expect(played.last, entry.$3);
      expect(
        (await rootBundle.load('assets/audio/${entry.$3}')).lengthInBytes,
        greaterThan(0),
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('search accepts names and symbols, highlights, and clears', (
    tester,
  ) async {
    await openExplore(tester);
    await tester.enterText(keyed('explore-search'), ' fE ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Locate'));
    await tester.pumpAndSettle();
    expect(keyed('explore-name-26'), findsOneWidget);
    expect(
      find.textContaining('Iron (Fe) is highlighted in gold.'),
      findsOneWidget,
    );
    final tile = tester.widget<AnimatedContainer>(
      find.descendant(
        of: keyed('explore-element-26'),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final decoration = tile.decoration! as BoxDecoration;
    expect((decoration.border! as Border).top.color, const Color(0xFFFFDF58));
    await tester.enterText(keyed('explore-search'), 'oxygen');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(keyed('explore-name-8'), findsOneWidget);
    await tester.enterText(keyed('explore-search'), 'not-an-element');
    await tester.tap(find.text('Locate'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No elements match'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(keyed('explore-search')).controller!.text,
      isEmpty,
    );
    expect(keyed('explore-element-118').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compare replaces either element and prevents duplicate pairs', (
    tester,
  ) async {
    final played = <String>[];
    await openExplore(tester, play: (name) async => played.add(name));
    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    await tester.tap(keyed('explore-element-11'));
    await tester.pumpAndSettle();
    expect(keyed('explore-name-8'), findsOneWidget);
    expect(keyed('explore-name-11'), findsOneWidget);
    final first = tester.getRect(keyed('explore-compare-0'));
    final second = tester.getRect(keyed('explore-compare-1'));
    expect(first.right, lessThan(second.left));
    for (final name in ['Oxygen', 'Sodium']) {
      await tester.tap(find.bySemanticsLabel('Play $name pronunciation'));
      await tester.pumpAndSettle();
    }
    expect(played, ['oxygen.mp3', 'Sodium.mp3']);
    await tester.tap(keyed('explore-name-8'));
    await tester.pumpAndSettle();
    await tester.tap(keyed('explore-element-17'));
    await tester.pumpAndSettle();
    expect(keyed('explore-name-17'), findsOneWidget);
    expect(keyed('explore-name-8'), findsNothing);
    await tester.tap(keyed('explore-element-11'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Choose a different element'), findsOneWidget);
    expect(keyed('explore-name-17'), findsOneWidget);
    await tester.tap(find.text('Done comparing'));
    await tester.pumpAndSettle();
    expect(keyed('explore-details'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'challenges validate guesses immediately and offer another target',
    (tester) async {
      await openExplore(tester);
      await tester.tap(find.text('Challenge'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Find Oxygen.'), findsOneWidget);
      await tester.tap(keyed('explore-element-11'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Not quite. That is Sodium. Try again!'),
        findsOneWidget,
      );
      await tester.tap(keyed('explore-element-8'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Correct! You found Oxygen.'), findsOneWidget);
      await tester.tap(find.text('Next challenge'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Find Oxygen.'), findsNothing);
      expect(find.textContaining('Find '), findsOneWidget);
      await tester.tap(find.text('Stop challenge'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Challenge ended.'), findsOneWidget);
    },
  );

  testWidgets('playback failures leave exploration usable', (tester) async {
    await openExplore(
      tester,
      play: (_) async => throw StateError('Audio unavailable'),
    );
    await tester.tap(find.bySemanticsLabel('Play Oxygen pronunciation'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unable to play Oxygen audio.'), findsOneWidget);
    await tester.tap(keyed('explore-element-26'));
    await tester.pumpAndSettle();
    expect(keyed('explore-name-26'), findsOneWidget);
  });

  testWidgets(
    'search and keyboard keep fullscreen geometry stable in both modes',
    (tester) async {
      await openExplore(tester);
      for (final compare in [false, true]) {
        if (compare) {
          await tester.tap(find.text('Compare'));
          await tester.pumpAndSettle();
        }
        final targets = <Finder>[
          keyed('explore-artboard'),
          keyed('explore-table'),
          keyed(compare ? 'explore-compare-0' : 'explore-details'),
          keyed('explore-search'),
          keyed('explore-element-1'),
          keyed('explore-element-8'),
          keyed('explore-element-118'),
          find.text('Locate'),
        ];
        final original = targets.map(tester.getRect).toList();
        void expectStableGeometry() {
          for (var index = 0; index < targets.length; index++) {
            expect(tester.getRect(targets[index]), original[index]);
          }
        }

        await tester.enterText(keyed('explore-search'), 'na');
        await tester.pumpAndSettle();
        expectStableGeometry();
        for (final keyboardHeight in [160.0, 220.0]) {
          tester.view.viewInsets = FakeViewPadding(bottom: keyboardHeight);
          await tester.pumpAndSettle();
          expectStableGeometry();
        }
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(keyed('explore-name-11'), findsOneWidget);
        expect(
          find.textContaining('Sodium (Na) is highlighted in gold.'),
          findsOneWidget,
        );
        expectStableGeometry();
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expectStableGeometry();
        await tester.tap(find.byTooltip('Clear search'));
        await tester.pumpAndSettle();
        expectStableGeometry();
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('Explore and Learn render identical element styles', (
    tester,
  ) async {
    await openExplore(tester);
    expect(find.byType(ElementTile), findsNWidgets(118));
    BoxDecoration decorationFor(String key) =>
        tester
                .widget<AnimatedContainer>(
                  find.descendant(
                    of: keyed(key),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration!
            as BoxDecoration;
    final styles = <int, BoxDecoration>{
      for (final number in [1, 6, 8, 11, 26, 57, 118])
        number: decorationFor('explore-element-$number'),
    };
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const LearnScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ElementTile), findsNWidgets(118));
    for (final entry in styles.entries) {
      expect(decorationFor('element-${entry.key}'), entry.value);
    }
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(480, 320),
    const Size(740, 320),
    const Size(844, 390),
    const Size(960, 540),
  ]) {
    testWidgets('Explore fits $size in both information and comparison modes', (
      tester,
    ) async {
      await openExplore(tester, size: size);
      for (final compare in [false, true]) {
        if (compare) {
          await tester.tap(find.text('Compare'));
          await tester.pumpAndSettle();
        }
        final screen = tester.getRect(keyed('explore-artboard'));
        final table = tester.getRect(keyed('explore-table'));
        expect(screen.size.width, closeTo(size.width, 0.01));
        expect(screen.size.height, closeTo(size.height, 0.01));
        expect(find.byType(SingleChildScrollView), findsNothing);
        for (var number = 1; number <= 118; number++) {
          final tile = keyed('explore-element-$number');
          final rect = tester.getRect(tile);
          expect(rect.width, closeTo(rect.height, 0.01));
          expect(table.contains(rect.topLeft), isTrue);
          expect(table.contains(rect.bottomRight), isTrue);
          expect(tile.hitTestable(), findsOneWidget);
        }
        final panel = tester.getRect(
          keyed(compare ? 'explore-compare-0' : 'explore-details'),
        );
        expect(panel.overlaps(table), isFalse);
        expect(screen.contains(panel.bottomRight), isTrue);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
