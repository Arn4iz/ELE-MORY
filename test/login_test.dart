import 'dart:convert';

import 'package:bcrypt/bcrypt.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/homescreen.dart';
import 'package:myapp/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account_test_helper.dart';

import 'package:myapp/local_accounts.dart';
import 'package:myapp/student_profile.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'offline accounts with the same name have independent progress',
    () async {
      SharedPreferences.setMockInitialValues({
        'studentProgress.v1.alex smith': '{"3.0":50}',
      });
      Future<StudentAccount> register(String username, bool keep) =>
          LocalAccounts.register(
            username: username,
            password: 'school-password',
            name: 'Alex Smith',
            age: '13',
            keepLegacyProgress: keep,
          );
      final first = await register('alex.one', true);
      final second = await register('alex.two', false);
      final original = StudentHistory.forAccount(first);
      await original.ready;
      expect(original.percent(3, 0), 50);
      original.saveCheckpoint('session3', {'lesson': 2}, 3, [0], [0.75]);
      await original.pendingWrites;
      final independent = StudentHistory.forAccount(second);
      await independent.ready;
      expect(independent.started(3, 0), isFalse);
      expect(await LocalAccounts.hasLegacyProgress('Alex Smith'), isFalse);
      await expectLater(
        register('ALEX.ONE', false),
        throwsA(isA<AccountError>()),
      );
      await expectLater(
        LocalAccounts.login('alex.one', 'incorrect'),
        throwsA(isA<AccountError>()),
      );
      final returning = await LocalAccounts.login(
        ' ALEX.ONE ',
        'school-password',
      );
      final restored = StudentHistory.forAccount(returning);
      await restored.ready;
      expect(returning.age, '13');
      expect(restored.checkpoint('session3'), {'lesson': 2});
      expect(restored.percent(3, 0), 75);
    },
  );
  testWidgets('Student login opens directly and fits landscape phones', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [
      const Size(480, 320),
      const Size(568, 320),
      const Size(600, 270),
      const Size(960, 480),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(home: LoginScreen(key: ValueKey(size))),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(2));
      await tester.tap(find.text('Register a student account'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(find.text('Choose your space'), findsNothing);
      expect(find.text('Teacher login'), findsNothing);
      expect(find.text('Back'), findsNothing);
      expect(find.text('First name'), findsWidgets);
      expect(find.text('Middle initial'), findsOneWidget);
      expect(find.text('Last name'), findsWidgets);
      expect(find.text('Age'), findsWidgets);
      final studentCard = tester.getRect(
        find.byKey(const ValueKey('login-card')),
      );
      expect((studentCard.center.dy - size.height / 2).abs(), lessThan(16));
      final pageScroll = find
          .descendant(
            of: find.byType(SingleChildScrollView).first,
            matching: find.byType(Scrollable),
          )
          .first;
      expect(
        tester.state<ScrollableState>(pageScroll).position.maxScrollExtent,
        lessThan(12),
        reason: 'student form at $size',
      );
      expect(
        tester.getRect(find.text('Continue')).bottom,
        lessThanOrEqualTo(size.height),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Student login validates details and opens Home', (tester) async {
    SharedPreferences.setMockInitialValues({
      'backgroundMusicEnabled.account.alex.smith': false,
    });
    tester.view.physicalSize = const Size(600, 270);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register a student account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsNothing);

    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.4;
    tester.view.viewInsets = const FakeViewPadding(bottom: 130);
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).at(0), 'Alex');
    await tester.enterText(find.byType(TextFormField).at(2), 'Smith');
    await tester.enterText(find.byType(TextFormField).at(3), '13');
    await tester.ensureVisible(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    tester.view.resetViewInsets();
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await submitCredentials(tester, register: true);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
      tester.widget<HomeScreen>(find.byType(HomeScreen)).studentName,
      'Alex Smith',
    );
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsNothing);
    expect(find.text('Log in'), findsOneWidget);
    await submitCredentials(tester);
    expect(tester.widget<HomeScreen>(find.byType(HomeScreen)).studentAge, '13');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Student login opens directly in portrait', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Teacher login'), findsNothing);
    expect(find.text('Log in').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Theme follows student login and the saved Settings toggle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'studentAccount.v1.alex.smith': jsonEncode({
        'name': 'Alex Smith',
        'age': '13',
        'passwordHash': BCrypt.hashpw(
          'school-password',
          BCrypt.gensalt(logRounds: 4),
        ),
      }),
    });
    addTearDown(() => SharedPreferences.setMockInitialValues({}));

    const theme =
        'theme_music/ivan_luzan-mobile-casual-video-game-music-158301.mp3';
    final cachedFiles = AudioCache.instance.loadedFiles;
    cachedFiles[theme] = Uri.base.resolve('assets/$theme');
    addTearDown(() => cachedFiles.remove(theme));

    final messenger = tester.binding.defaultBinaryMessenger;
    final audioCalls = <String>[];
    final systemCalls = <String>[];
    MockStreamHandlerEventSink? playerEvents;
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (_) async => null,
    );
    messenger.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async {
        audioCalls.add(call.method);
        if (call.method == 'create') {
          final playerId = call.arguments['playerId'];
          messenger.setMockStreamHandler(
            EventChannel('xyz.luan/audioplayers/events/$playerId'),
            MockStreamHandler.inline(
              onListen: (_, events) {
                playerEvents = events;
              },
            ),
          );
        }
        if (call.method == 'setSourceUrl') {
          playerEvents!.success({'event': 'audio.onPrepared', 'value': true});
        }
        return null;
      },
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      systemCalls.add(call.method);
      return null;
    });

    Future<void> openLogin() async {
      await tester.pumpWidget(
        MaterialApp(key: UniqueKey(), home: const LoginScreen()),
      );
      await tester.pump();
    }

    Future<void> openSettings() async {
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await openLogin();
    expect(audioCalls, isEmpty);
    await submitCredentials(tester);
    expect(audioCalls, contains('resume'));

    await openSettings();
    final toggle = find.byType(SwitchListTile);
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pump();
    expect(audioCalls, contains('stop'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('backgroundMusicEnabled.account.alex.smith'), isFalse);

    audioCalls.clear();
    await openLogin();
    await submitCredentials(tester);
    expect(audioCalls, isNot(contains('resume')));
    await openSettings();
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    await tester.tap(toggle);
    await tester.pump();
    expect(audioCalls, contains('resume'));
    expect(prefs.getBool('backgroundMusicEnabled.account.alex.smith'), isTrue);

    await tester.ensureVisible(find.text('Quit App'));
    await tester.tap(find.text('Quit App'));
    await tester.pump();
    expect(systemCalls, contains('SystemNavigator.pop'));
    expect(
      audioCalls.lastIndexOf('stop'),
      greaterThan(audioCalls.lastIndexOf('resume')),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
