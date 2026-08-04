import 'package:audioplayers/audioplayers.dart';

/// Quản lý toàn bộ âm thanh trong game Ai là triệu phú.
///
/// Sử dụng:
/// - _bgPlayer  : Nhạc nền
/// - _sfxPlayer : Hiệu ứng âm thanh
class AudioService {
  AudioService._internal();

  static final AudioService _instance = AudioService._internal();

  factory AudioService() => _instance;

  final AudioPlayer _bgPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool _isMuted = false;

  bool get isMuted => _isMuted;

  //==================== PRIVATE ====================

  Future<void> _playBackground(
    String asset, {
    ReleaseMode releaseMode = ReleaseMode.loop,
  }) async {
    if (_isMuted) return;

    await _bgPlayer.stop();
    await _bgPlayer.setReleaseMode(releaseMode);
    await _bgPlayer.play(AssetSource(asset));
  }

  Future<void> _playEffect(String asset) async {
    if (_isMuted) return;

    await _sfxPlayer.stop();
    await _sfxPlayer.play(AssetSource(asset));
  }

  //==================== BACKGROUND ====================

  Future<void> playBackground(int questionIndex) async {
    String asset;

    if (questionIndex < 5) {
      asset = 'audio/bg1_5.ogg';
    } else if (questionIndex < 10) {
      asset = 'audio/bg6_10.ogg';
    } else {
      asset = 'audio/bg11_15.ogg';
    }

    await _playBackground(asset);
  }

  Future<void> playGreeting() async {
    await _playBackground(
      'audio/greeting.mp3',
      releaseMode: ReleaseMode.stop,
    );
  }

  Future<void> playFinish() async {
    await _playBackground(
      'audio/finish.ogg',
      releaseMode: ReleaseMode.stop,
    );
  }

  Future<void> stopBackground() async {
    await _bgPlayer.stop();
  }

  //==================== SOUND EFFECT ====================

  Future<void> playCorrect() async {
    await _playEffect('audio/correct.mp3');
  }

  Future<void> playWrong() async {
    await _playEffect('audio/wrong.mp3');
  }

  Future<void> playMilestone() async {
    await _playEffect('audio/milestone.ogg');
  }

  //==================== SETTINGS ====================

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;

    final volume = _isMuted ? 0.0 : 1.0;

    await _bgPlayer.setVolume(volume);
    await _sfxPlayer.setVolume(volume);
  }

  Future<void> dispose() async {
    await _bgPlayer.dispose();
    await _sfxPlayer.dispose();
  }
}