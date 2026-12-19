import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/main.dart' as app;

void main() {
  testWidgets('startup requests immersive fullscreen and keeps landscape', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });
    await app.main();
    await tester.pump();
    expect(
      calls
          .singleWhere(
            (call) => call.method == 'SystemChrome.setEnabledSystemUIMode',
          )
          .arguments,
      'SystemUiMode.immersiveSticky',
    );
    expect(
      calls
          .singleWhere(
            (call) => call.method == 'SystemChrome.setPreferredOrientations',
          )
          .arguments,
      ['DeviceOrientation.landscapeLeft', 'DeviceOrientation.landscapeRight'],
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'fullscreen removes system gutters and preserves keyboard insets',
    (tester) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, left: 30, right: 48);
      tester.view.viewPadding = const FakeViewPadding(
        top: 24,
        left: 30,
        right: 48,
        bottom: 20,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const app.ElemoryApp());
      await tester.pump();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      late MediaQueryData routeMedia;
      navigator.push(
        MaterialPageRoute<void>(
          builder: (context) {
            routeMedia = MediaQuery.of(context);
            return const Scaffold(body: SafeArea(child: SizedBox.expand()));
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(routeMedia.padding, EdgeInsets.zero);
      expect(routeMedia.viewPadding, EdgeInsets.zero);
      expect(tester.getSize(find.byType(SafeArea).last), const Size(960, 540));

      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      await tester.pumpAndSettle();
      expect(routeMedia.padding, EdgeInsets.zero);
      expect(routeMedia.viewInsets.bottom, 180);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
