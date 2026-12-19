import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/audio_balance.dart';

class _Player implements AudioPlayer {
  final states = StreamController<PlayerState>.broadcast();
  final volumes = <double>[];
  @override
  PlayerState state = PlayerState.stopped;
  bool failPlayback = false;
  double? musicVolumeAtStart;
  _Player? music;

  @override
  Stream<PlayerState> get onPlayerStateChanged => states.stream;

  @override
  Future<void> setVolume(double volume) async => volumes.add(volume);

  @override
  Future<void> setAudioContext(AudioContext context) async {}

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    if (failPlayback) throw StateError('Playback failed');
    musicVolumeAtStart = music?.volumes.last;
    changeState(PlayerState.playing);
  }

  void changeState(PlayerState value) {
    state = value;
    states.add(value);
  }

  @override
  Future<void> dispose() async {
    changeState(PlayerState.disposed);
    await states.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Player music;
  late _Player sound;
  late ForegroundAudioPlayer foreground;

  setUp(() async {
    music = _Player();
    sound = _Player()..music = music;
    foreground = ForegroundAudioPlayer(player: sound);
    await AudioBalance.instance.attachMusic(music);
  });

  tearDown(() async {
    AudioBalance.instance.detachMusic(music);
    await foreground.dispose();
    await music.dispose();
  });

  test(
    'ducks before playback and restores gradually after completion',
    () async {
      await foreground.play(AssetSource('audio/oxygen.mp3'));
      expect(sound.musicVolumeAtStart, AudioBalance.duckedVolume);
      sound.changeState(PlayerState.completed);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(music.volumes.last, greaterThan(AudioBalance.duckedVolume));
      expect(music.volumes.last, lessThan(AudioBalance.musicVolume));
      await Future<void>.delayed(const Duration(milliseconds: 750));
      expect(music.volumes.last, AudioBalance.musicVolume);
    },
  );

  test('overlapping sounds keep music low until both finish', () async {
    final other = _Player();
    final second = ForegroundAudioPlayer(player: other);
    await foreground.play(AssetSource('audio/oxygen.mp3'));
    await second.play(AssetSource('audio/success.MP3'));
    sound.changeState(PlayerState.completed);
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(music.volumes.last, AudioBalance.duckedVolume);
    await second.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 750));
    expect(music.volumes.last, AudioBalance.musicVolume);
  });

  test('new playback cancels a music recovery already in progress', () async {
    await foreground.play(AssetSource('audio/oxygen.mp3'));
    sound.changeState(PlayerState.completed);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await foreground.play(AssetSource('audio/success.MP3'));
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(music.volumes.last, AudioBalance.duckedVolume);
  });

  test('failed playback releases the music reduction', () async {
    sound.failPlayback = true;
    await expectLater(
      foreground.play(AssetSource('audio/missing.mp3')),
      throwsStateError,
    );
    await Future<void>.delayed(const Duration(milliseconds: 750));
    expect(music.volumes.last, AudioBalance.musicVolume);
  });

  test('detaching music cancels an outstanding recovery', () async {
    await foreground.play(AssetSource('audio/oxygen.mp3'));
    sound.changeState(PlayerState.completed);
    await Future<void>.delayed(Duration.zero);
    AudioBalance.instance.detachMusic(music);
    final volumeChanges = music.volumes.length;
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(music.volumes.length, volumeChanges);
  });
}
