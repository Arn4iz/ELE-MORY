import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/session2.dart';
import 'package:myapp/session3.dart';
import 'package:myapp/session4.dart';
import 'package:myapp/session5.dart';
import 'package:myapp/session6.dart';
import 'package:myapp/session7.dart';
import 'package:myapp/session8.dart';
import 'package:myapp/homescreen.dart';
import 'package:myapp/learn.dart';
import 'package:myapp/map.dart';
import 'package:myapp/student_profile.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));

Future<void> openMap(
  WidgetTester tester, {
  Size size = const Size(844, 390),
  bool unlockAll = false,
}) async {
  rootBundle.clear();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (unlockAll) {
    await tester.runAsync(() async {
      final history = StudentHistory('Alex');
      for (var session = 1; session < 8; session++) {
        await history.record(
          session,
          List.filled(profileActivities[session - 1].length, 1),
        );
      }
    });
  }
  await tester.pumpWidget(
    const MaterialApp(home: HomeScreen(studentName: 'Alex')),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel('Map'));
  await tester.pumpAndSettle();
  expect(find.byType(MapScreen), findsOneWidget);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('cleaned artwork has transparent corners and solid interiors', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final file in [
        for (var index = 1; index <= 8; index++)
          'session${index}_card_transparent.png',
        'logo_transparent.png',
        'sessions_header_transparent.png',
        'back_button_transparent.png',
        'home_button_transparent.png',
      ]) {
        final data = await rootBundle.load('assets/sessions/$file');
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        final image = frame.image;
        final pixels = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        int alpha(int x, int y) =>
            pixels.getUint8((y * image.width + x) * 4 + 3);
        expect(
          [
            alpha(0, 0),
            alpha(image.width - 1, 0),
            alpha(0, image.height - 1),
            alpha(image.width - 1, image.height - 1),
          ],
          everyElement(0),
          reason: file,
        );
        expect(
          [for (var x = 0; x < image.width; x++) alpha(x, image.height ~/ 2)],
          contains(greaterThanOrEqualTo(250)),
          reason: file,
        );
        image.dispose();
        codec.dispose();
      }
    });
  });
  testWidgets('Map opens from Home, uses session artwork, and Back returns', (
    tester,
  ) async {
    await openMap(tester);
    final background = tester.widget<Image>(keyed('sessions-background'));
    expect(
      (background.image as AssetImage).assetName,
      'assets/sessions/Picture10.png',
    );
    expect(background.fit, BoxFit.cover);
    for (var index = 1; index <= 8; index++) {
      final image = tester.widget<Image>(
        find
            .descendant(
              of: keyed('session-$index'),
              matching: find.byType(Image),
            )
            .first,
      );
      expect(
        (image.image as AssetImage).assetName,
        index == 2
            ? 'assets/session2/session2_button.png'
            : index == 3
            ? 'assets/session3/session3_button.png'
            : index == 4
            ? 'assets/session4/session4_button.png'
            : index == 5
            ? 'assets/session5/session5_button.png'
            : index == 6
            ? 'assets/session6/button logo.png'
            : index == 7
            ? 'assets/session7/button logo.png'
            : index == 8
            ? 'assets/session8/button logo.png'
            : 'assets/sessions/session${index}_card_transparent.png',
      );
      expect(keyed('session-$index').hitTestable(), findsOneWidget);
    }
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(MapScreen), findsNothing);
  });

  testWidgets('Sessions 2 through 8 open and Back returns to Sessions', (
    tester,
  ) async {
    await openMap(tester, unlockAll: true);
    for (final entry in <(int, Type)>[
      (2, Session2Screen),
      (3, Session3Screen),
      (4, Session4Screen),
      (5, Session5Screen),
      (6, Session6Screen),
      (7, Session7Screen),
      (8, Session8Screen),
    ]) {
      await tester.tap(keyed('session-${entry.$1}'));
      await tester.pumpAndSettle();
      expect(find.byType(entry.$2), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(MapScreen), findsOneWidget);
    }
  });

  testWidgets('Session 1 returns to the existing Home dashboard', (
    tester,
  ) async {
    await openMap(tester);
    final home = tester.widget<HomeScreen>(
      find.byType(HomeScreen, skipOffstage: false),
    );
    await tester.tap(keyed('session-1'));
    await tester.pumpAndSettle();
    expect(tester.widget<HomeScreen>(find.byType(HomeScreen)), same(home));
    expect(find.byType(MapScreen), findsNothing);

    await tester.tap(find.bySemanticsLabel('Learn'));
    await tester.pumpAndSettle();
    expect(find.byType(LearnScreen), findsOneWidget);
  });

  testWidgets('Session 8 Home returns to the home screen', (tester) async {
    await openMap(tester, unlockAll: true);
    await tester.tap(keyed('session-8'));
    await tester.pumpAndSettle();
    expect(find.byType(Session8Screen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('new students can open only Session 1', (tester) async {
    await openMap(tester);
    expect(keyed('session-1-lock'), findsNothing);
    for (var session = 2; session <= 8; session++) {
      expect(keyed('session-$session-lock'), findsOneWidget);
      expect(
        tester.widget<Semantics>(keyed('session-$session')).properties.enabled,
        isFalse,
      );
      await tester.tap(keyed('session-$session'));
      await tester.pumpAndSettle();
      expect(find.byType(MapScreen), findsOneWidget);
    }
  });

  testWidgets('completing Session 1 unlocks only Session 2 on the map', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await StudentHistory('Alex')
          .record(1, List.filled(profileActivities[0].length, 1));
    });
    await openMap(tester);
    expect(keyed('session-2-lock'), findsNothing);
    expect(keyed('session-3-lock'), findsOneWidget);
    await tester.tap(keyed('session-2'));
    await tester.pumpAndSettle();
    expect(find.byType(Session2Screen), findsOneWidget);
  });

  for (final size in [
    const Size(480, 320),
    const Size(740, 320),
    const Size(844, 390),
    const Size(960, 540),
  ]) {
    testWidgets('Sessions fits $size in an aligned four-column two-row grid', (
      tester,
    ) async {
      await openMap(tester, size: size);
      final screen = tester.getRect(keyed('sessions-artboard'));
      expect(screen.width, closeTo(size.width, 0.01));
      expect(screen.height, closeTo(size.height, 0.01));
      final logo = tester.getRect(keyed('sessions-logo'));
      final title = tester.getRect(keyed('sessions-title'));
      expect(logo.center.dx, closeTo(screen.center.dx, 0.01));
      expect(title.center.dx, closeTo(screen.center.dx, 0.01));
      expect(logo.bottom, lessThanOrEqualTo(title.top + 0.01));
      final back = tester.getRect(find.bySemanticsLabel('Back'));
      final home = tester.getRect(find.bySemanticsLabel('Home'));
      expect(back.top, closeTo(home.top, 0.01));
      expect(back.overlaps(logo), isFalse);
      expect(home.overlaps(logo), isFalse);
      final cards = [
        for (var index = 1; index <= 8; index++)
          tester.getRect(keyed('session-$index')),
      ];
      double? gap;
      for (var index = 0; index < cards.length; index++) {
        final card = cards[index];
        expect(card.width, closeTo(cards.first.width, 0.01));
        expect(card.height, closeTo(cards.first.height, 0.01));
        expect(screen.contains(card.topLeft), isTrue);
        expect(screen.contains(card.bottomRight), isTrue);
        expect(card.top, greaterThan(title.bottom));
        expect(card.top, closeTo(cards[index < 4 ? 0 : 4].top, 0.01));
        if (index % 4 > 0) {
          final spacing = card.left - cards[index - 1].right;
          expect(spacing, greaterThan(0));
          if (gap != null) expect(spacing, closeTo(gap, 0.01));
          gap = spacing;
        }
        if (index >= 4) {
          expect(card.left, closeTo(cards[index - 4].left, 0.01));
          expect(card.top, greaterThan(cards[index - 4].bottom));
        }
      }
      expect(find.byType(Scrollable), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
