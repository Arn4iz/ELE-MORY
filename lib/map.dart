import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'student_profile.dart';

import 'session2.dart';
import 'session3.dart';
import 'session4.dart';
import 'session5.dart';
import 'session6.dart';
import 'session7.dart';
import 'session8.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.history, this.session3});
  final StudentHistory? history;
  final Session3Progress? session3;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final StudentHistory history = widget.history ?? StudentHistory(null);

  static const _assets = 'assets/sessions/';
  static const _lessons = sessionTitles;

  Future<void> _openSession(BuildContext context, int index) async {
    await history.ready;
    if (!context.mounted || !history.isSessionUnlocked(index + 1)) return;
    if (index == 0) {
      Navigator.of(context).pop();
      return;
    }

    final Widget? screen = switch (index) {
      1 => const Session2Screen(),
      2 => Session3Screen(progress: widget.session3),
      3 => const Session4Screen(),
      4 => const Session5Screen(),
      5 => const Session6Screen(),
      6 => const Session7Screen(),
      7 => const Session8Screen(),
      _ => null,
    };
    if (screen != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProgressScope(history: history, child: screen),
        ),
      );
      if (mounted) setState(() {});
      return;
    }
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_lessons[index]),
        content: Text('${_lessons[index]} is coming soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: history.ready,
    builder: (context, snapshot) =>
        snapshot.connectionState == ConnectionState.done
        ? _buildMap(context)
        : const Scaffold(
            backgroundColor: Color(0xFF020A45),
            body: Center(child: CircularProgressIndicator()),
          ),
  );

  Widget _buildMap(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF020A45),
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            '${_assets}Picture10.png',
            key: const ValueKey('sessions-background'),
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = math.min(
                constraints.maxWidth / 840,
                constraints.maxHeight / 472,
              );
              final width = constraints.maxWidth / scale;
              final height = constraints.maxHeight / scale;
              final sideMargin = width * 0.075;
              return FittedBox(
                child: SizedBox(
                  key: const ValueKey('sessions-artboard'),
                  width: width,
                  height: height,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 2,
                        left: (width - 180) / 2,
                        width: 180,
                        height: 56,
                        child: Image.asset(
                          '${_assets}logo_transparent.png',
                          key: const ValueKey('sessions-logo'),
                          fit: BoxFit.contain,
                          semanticLabel: 'Elemory',
                        ),
                      ),
                      Positioned(
                        top: 58,
                        left: (width - 330) / 2,
                        width: 330,
                        height: 76,
                        child: Image.asset(
                          '${_assets}sessions_header_transparent.png',
                          key: const ValueKey('sessions-title'),
                          fit: BoxFit.contain,
                          semanticLabel: 'Sessions. Choose a lesson to begin.',
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        width: 104,
                        height: 48,
                        child: _imageButton(
                          label: 'Back',
                          image: 'back_button_transparent.png',
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 12,
                        width: 104,
                        height: 48,
                        child: _imageButton(
                          label: 'Home',
                          image: 'home_button_transparent.png',
                          onTap: () =>
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst),
                        ),
                      ),
                      Positioned(
                        top: 140,
                        bottom: 20,
                        left: sideMargin,
                        right: sideMargin,
                        child: Column(
                          key: const ValueKey('sessions-grid'),
                          children: [
                            for (var row = 0; row < 2; row++) ...[
                              if (row > 0) const SizedBox(height: 14),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (
                                      var column = 0;
                                      column < 4;
                                      column++
                                    ) ...[
                                      if (column > 0) const SizedBox(width: 14),
                                      Expanded(
                                        child: _imageButton(
                                          key: ValueKey(
                                            'session-${row * 4 + column + 1}',
                                          ),
                                          label:
                                              'Session ${row * 4 + column + 1}: ${_lessons[row * 4 + column]}',
                                          image: row == 0 && column == 1
                                              ? 'assets/session2/session2_button.png'
                                              : row == 0 && column == 2
                                              ? 'assets/session3/session3_button.png'
                                              : row == 0 && column == 3
                                              ? 'assets/session4/session4_button.png'
                                              : row == 1 && column == 0
                                              ? 'assets/session5/session5_button.png'
                                              : row == 1 && column == 1
                                              ? 'assets/session6/button logo.png'
                                              : row == 1 && column == 2
                                              ? 'assets/session7/button logo.png'
                                              : row == 1 && column == 3
                                              ? 'assets/session8/button logo.png'
                                              : 'session${row * 4 + column + 1}_card_transparent.png',
                                          fit: BoxFit.fill,
                                          locked: !history.isSessionUnlocked(
                                            row * 4 + column + 1,
                                          ),
                                          previousSession: row * 4 + column,
                                          onTap: () => _openSession(
                                            context,
                                            row * 4 + column,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );

  Widget _imageButton({
    Key? key,
    required String label,
    required String image,
    required VoidCallback onTap,
    BoxFit fit = BoxFit.contain,
    bool locked = false,
    int? previousSession,
  }) => Semantics(
    key: key,
    label: label,
    button: true,
    enabled: !locked,
    hint: locked ? 'Complete Session $previousSession to unlock' : null,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: locked ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Opacity(
              opacity: locked ? 0.4 : 1,
              child: Image.asset(
                image.startsWith('assets/') ? image : '$_assets$image',
                fit: fit,
                excludeFromSemantics: true,
              ),
            ),
            if (locked)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xDD031443),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0x8867DFFF)),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x5500BFFF),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/lock_icon/image.png',
                            key: ValueKey(
                              'session-${previousSession! + 1}-lock',
                            ),
                            width: 46,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xEE031443),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Complete Session $previousSession',
                          style: const TextStyle(
                            color: Color(0xFFCFEEFF),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
