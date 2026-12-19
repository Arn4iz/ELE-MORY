import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show AppExitType;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';
import 'audio_balance.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login.dart';
import 'local_accounts.dart';
import 'learn.dart';
import 'explore.dart';
import 'simulate.dart';
import 'play.dart';
import 'map.dart';
import 'session3.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.studentName, this.studentAge}) : account = null;

  HomeScreen.signedIn(StudentAccount student, {super.key})
      : account = student, studentName = student.name, studentAge = student.age;

  final StudentAccount? account;
  final String? studentName;
  final String? studentAge;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _assetPath = 'assets/home_screen/';
  String get _musicPreference => widget.account == null
      ? 'backgroundMusicEnabled'
      : 'backgroundMusicEnabled.account.${widget.account!.username}';
  static const _themePath =
      'theme_music/ivan_luzan-mobile-casual-video-game-music-158301.mp3';

  final _musicEnabled = ValueNotifier<bool?>(null);
  SharedPreferences? _preferences;
  AudioPlayer? _musicPlayer;
  Future<void> _musicOperation = Future.value();
  late final _history = widget.account == null
      ? StudentHistory(widget.studentName)
      : StudentHistory.forAccount(widget.account!);
  final _session3 = Session3Progress();
  bool _quitting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadMusicPreference());
  }

  Future<void> _loadMusicPreference() async {
    var enabled = true;
    try {
      _preferences = await SharedPreferences.getInstance();
      enabled = _preferences?.getBool(_musicPreference) ?? true;
    } catch (error) {
      debugPrint('Could not load the music preference: $error');
    }
    if (!mounted || _quitting) return;
    _musicEnabled.value = enabled;
    _musicOperation = _syncMusic();
  }

  bool get _shouldPlayMusic =>
      mounted &&
      !_quitting &&
      widget.studentName != null &&
      _musicEnabled.value == true;

  Future<void> _syncMusic() async {
    try {
      if (!_shouldPlayMusic) {
        AudioBalance.instance.detachMusic(_musicPlayer);
        await _musicPlayer?.stop();
        return;
      }
      final player = _musicPlayer ??= AudioPlayer();
      if (player.state == PlayerState.playing) return;
      await player.setReleaseMode(ReleaseMode.loop);
      await AudioBalance.instance.attachMusic(player);
      await player.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
            .build(),
      );
      await player.setSource(AssetSource(_themePath));
      if (_shouldPlayMusic) {
        await player.resume();
      }
    } catch (error) {
      debugPrint('Could not update the background music: $error');
    }
  }

  void _setMusicEnabled(bool enabled) {
    _musicEnabled.value = enabled;
    _musicOperation = _musicOperation.then((_) async {
      await Future.wait([_syncMusic(), _saveMusicPreference(enabled)]);
    });
  }

  Future<void> _saveMusicPreference(bool enabled) async {
    try {
      await _preferences?.setBool(_musicPreference, enabled);
    } catch (error) {
      debugPrint('Could not save the music preference: $error');
    }
  }

  Future<void> _showSettings() async {
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Settings'),
        scrollable: true,
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<bool?>(
                valueListenable: _musicEnabled,
                builder: (context, enabled, child) => SwitchListTile(
                  secondary: Icon(
                    enabled == true ? Icons.volume_up : Icons.volume_off,
                  ),
                  title: const Text('Background music'),
                  value: enabled ?? false,
                  onChanged: enabled == null ? null : _setMusicEnabled,
                ),
              ),
              if (widget.account != null)
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Log out'),
                  onTap: () => Navigator.of(dialogContext).pop('logout'),
                ),
              ListTile(
                leading: const Icon(Icons.exit_to_app),
                title: const Text('Quit App'),
                onTap: () => Navigator.of(dialogContext).pop('quit'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    if (action == null || !mounted || _quitting) return;
    _quitting = true;
    await _history.pendingWrites;
    await _musicOperation;
    await _syncMusic();
    if (!mounted) return;

    if (action == 'logout' || kIsWeb) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
    } else if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      await SystemNavigator.pop();
    } else {
      await ServicesBinding.instance.exitApplication(AppExitType.required);
    }
  }

  @override
  void dispose() {
    AudioBalance.instance.detachMusic(_musicPlayer);
    _musicEnabled.dispose();
    unawaited(
      _musicOperation.then((_) async {
        try {
          await _musicPlayer?.dispose();
        } catch (error) {
          debugPrint('Could not release the background music player: $error');
        }
      }),
    );
    super.dispose();
  }

  Future<void> _openProfile() async {
    await _history.ready;
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => StudentProfile(
        name: widget.studentName,
        age: widget.studentAge,
        history: _history,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020A45),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              '${_assetPath}Picture10.png',
              fit: BoxFit.fill,
              semanticLabel: 'Futuristic science laboratory',
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                const referenceWidth = 836.0;
                const referenceHeight = 470.5;
                final width = math.max(
                  referenceWidth,
                  referenceHeight * constraints.biggest.aspectRatio,
                );
                final center = width / 2;

                return FittedBox(
                  child: SizedBox(
                    width: width,
                    height: referenceHeight,
                    child: Stack(
                      children: [
                        Positioned(
                          left: center - 148,
                          top: 35,
                          width: 296,
                          height: 296,
                          child: Image.asset(
                            '${_assetPath}elemoryanimation.gif',
                            fit: BoxFit.contain,
                            semanticLabel: 'Elemory: Explore, Learn, Master',
                          ),
                        ),
                        _imageButton(
                          label: 'Learn',
                          image: 'Picture2.png',
                          left: center - 268,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProgressScope(
                                history: _history,
                                child: const LearnScreen(),
                              ),
                            ),
                          ),
                        ),
                        _imageButton(
                          label: 'Explore',
                          image: 'Picture3.png',
                          left: center - 129,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProgressScope(
                                history: _history,
                                child: const ExploreScreen(),
                              ),
                            ),
                          ),
                        ),
                        _imageButton(
                          label: 'Simulate',
                          image: 'Picture4.png',
                          left: center + 3,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProgressScope(
                                history: _history,
                                child: const SimulateScreen(),
                              ),
                            ),
                          ),
                        ),
                        _imageButton(
                          label: 'Play',
                          image: 'Picture5.png',
                          left: center + 139,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProgressScope(
                                history: _history,
                                child: const PlayScreen(),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 19,
                          left: 46,
                          child: _cornerButton(
                            label: 'Map',
                            image: 'map.png',
                            imageScale: 1.2,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => MapScreen(history: _history, session3: _session3),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 19,
                          right: 21,
                          child: Row(
                            children: [
                              _cornerButton(
                                label: 'Profile',
                                image: 'Picture9.png',
                                onTap: _openProfile,
                              ),
                              const SizedBox(width: 6),
                              _cornerButton(
                                label: 'Settings',
                                image: 'Picture8.png',
                                onTap: _showSettings,
                              ),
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
  }

  Widget _imageButton({
    required String label,
    required String image,
    required double left,
    required VoidCallback onTap,
  }) {
    return Positioned(
      left: left,
      top: 334,
      width: 128,
      height: 91,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              '$_assetPath$image',
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cornerButton({
    required String label,
    required String image,
    required VoidCallback onTap,
    double imageScale = 1,
  }) {
    return SizedBox(
      width: 45,
      height: 45,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(21),
            child: ClipRect(
              child: Transform.scale(
                scale: imageScale,
                child: Image.asset(
                  '$_assetPath$image',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
