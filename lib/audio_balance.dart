import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Coordinates the music with all pronunciation and gameplay players.
class AudioBalance {
  AudioBalance._();

  static final instance = AudioBalance._();
  static const musicVolume = 0.25;
  static const duckedVolume = 0.05;

  final _foreground = <ForegroundAudioPlayer>{};
  AudioPlayer? _music;
  double _volume = musicVolume;
  int _fadeRevision = 0;

  Future<void> attachMusic(AudioPlayer player) async {
    _music = player;
    await _setVolume(_foreground.isEmpty ? musicVolume : duckedVolume);
  }

  void detachMusic(AudioPlayer? player) {
    if (!identical(_music, player)) return;
    _fadeRevision++;
    _music = null;
  }

  Future<void> _duck(ForegroundAudioPlayer player) async {
    _foreground.add(player);
    // Apply the reduction before starting the foreground sound.
    await _setVolume(duckedVolume);
  }

  void _release(ForegroundAudioPlayer player) {
    if (_foreground.remove(player) && _foreground.isEmpty) {
      unawaited(_restore());
    }
  }

  Future<void> _setVolume(double volume) async {
    _fadeRevision++;
    _volume = volume;
    try {
      await _music?.setVolume(volume);
    } catch (error) {
      debugPrint('Could not balance background music: $error');
    }
  }

  Future<void> _restore() async {
    final revision = ++_fadeRevision;
    final player = _music;
    if (player == null) return;
    final start = _volume;
    try {
      // Twenty small steps restore the music over 600 milliseconds.
      for (var step = 1; step <= 20; step++) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        if (revision != _fadeRevision) return;
        _volume = start + (musicVolume - start) * step / 20;
        await player.setVolume(_volume);
      }
    } catch (error) {
      debugPrint('Could not restore background music: $error');
    }
  }
}

/// Keeps music ducked for actual playback, including overlapping sounds.
class ForegroundAudioPlayer {
  ForegroundAudioPlayer({@visibleForTesting AudioPlayer? player})
    : _player = player ?? AudioPlayer() {
    _states = _player.onPlayerStateChanged.listen(
      (_) => _releaseIfIdle(),
      onError: (Object error) => AudioBalance.instance._release(this),
    );
  }

  final AudioPlayer _player;
  late final StreamSubscription<PlayerState> _states;
  late final Future<void> _ready = _player.setAudioContext(
    AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
  );
  int _pendingPlays = 0;
  bool _disposed = false;

  Future<void> play(Source source) async {
    if (_disposed) return;
    _pendingPlays++;
    try {
      await AudioBalance.instance._duck(this);
      await _ready;
      if (_disposed) return;
      await _player.play(source);
    } finally {
      _pendingPlays--;
      _releaseIfIdle();
    }
  }

  void _releaseIfIdle() {
    if (_pendingPlays == 0 && _player.state != PlayerState.playing) {
      AudioBalance.instance._release(this);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    try {
      await _player.dispose();
    } finally {
      await _states.cancel();
      AudioBalance.instance._release(this);
    }
  }
}
