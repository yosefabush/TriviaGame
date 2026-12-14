import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Background music and the "correct answer" sound effect.
///
/// Audio failures (missing plugin, autoplay blocked on web, no output device)
/// are logged and ignored: sound is never allowed to break the game.
abstract class AudioService {
  factory AudioService() = _PlayerAudioService;
  factory AudioService.silent() = _SilentAudioService;

  bool get musicOn;
  Future<void> setMusic(bool on);
  Future<void> playCorrect();
  Future<void> dispose();
}

class _PlayerAudioService implements AudioService {
  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _effects = AudioPlayer();
  bool _musicOn = false;

  @override
  bool get musicOn => _musicOn;

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Audio unavailable: $e');
    }
  }

  @override
  Future<void> setMusic(bool on) async {
    _musicOn = on;
    await _guard(() async {
      if (on) {
        await _music.setReleaseMode(ReleaseMode.loop);
        await _music.setVolume(0.4);
        await _music.play(AssetSource('sounds/music.mp3'));
      } else {
        await _music.stop();
      }
    });
  }

  @override
  Future<void> playCorrect() =>
      _guard(() => _effects.play(AssetSource('sounds/correct.wav')));

  @override
  Future<void> dispose() => _guard(() async {
        await _music.dispose();
        await _effects.dispose();
      });
}

class _SilentAudioService implements AudioService {
  bool _musicOn = false;

  @override
  bool get musicOn => _musicOn;

  @override
  Future<void> setMusic(bool on) async => _musicOn = on;

  @override
  Future<void> playCorrect() async {}

  @override
  Future<void> dispose() async {}
}
