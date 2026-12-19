import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'loading.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const ElemoryApp());
}

class ElemoryApp extends StatelessWidget {
  const ElemoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elemory',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        // Hidden system bars must not leave SafeArea gutters on any route.
        // Keep viewInsets intact so login fields still avoid the keyboard.
        data: MediaQuery.of(context)
            .copyWith(padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero),
        child: child!,
      ),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const LoadingScreen(),
    );
  }
}
