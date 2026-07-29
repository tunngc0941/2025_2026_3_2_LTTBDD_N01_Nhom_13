import 'package:audioplayers/audioplayers.dart';

/// Quản lý toàn bộ âm thanh trong game Ai là triệu phú.
///
/// Sử dụng 2 player riêng:
///  - [_bgPlayer]  : nhạc nền (loop).
///  - [_sfxPlayer] : hiệu ứng âm thanh (đúng/sai/milestone).
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _bgPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool _isMuted = false;
  bool get isMuted => _isMuted;

  // ─── Nhạc nền ────────────────────────────────────────────────

  /// Phát nhạc nền theo mức câu hỏi (1-5, 6-10, 11-15).
  Future<void> playBackground(int questionIndex) async {
    if (_isMuted) return;
    String assetPath;
    if (questionIndex < 5) {
      assetPath = 'audio/bg1_5.ogg';
    } else if (questionIndex < 10) {
      assetPath = 'audio/bg6_10.ogg';
    } else {
      assetPath = 'audio/bg11_15.ogg';
    }
    await _bgPlayer.stop();
    await _bgPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgPlayer.play(AssetSource(assetPath));
  }

  /// Phát nhạc lời chào mở đầu game.
  Future<void> playGreeting() async {
    if (_isMuted) return;
    await _bgPlayer.stop();
    await _bgPlayer.setReleaseMode(ReleaseMode.stop);
    await _bgPlayer.play(AssetSource('audio/greeting.mp3'));
  }

  /// Phát nhạc chiến thắng (finish).
  Future<void> playFinish() async {
    if (_isMuted) return;
    await _bgPlayer.stop();
    await _bgPlayer.setReleaseMode(ReleaseMode.stop);
    await _bgPlayer.play(AssetSource('audio/finish.ogg'));
  }

  /// Dừng nhạc nền.
  Future<void> stopBackground() async {
    await _bgPlayer.stop();
  }

  // ─── Hiệu ứng âm thanh ───────────────────────────────────────

  /// Phát âm thanh chọn đáp án đúng.
  Future<void> playCorrect() async {
    if (_isMuted) return;
    await _sfxPlayer.stop();
    await _sfxPlayer.play(AssetSource('audio/correct.mp3'));
  }

  /// Phát âm thanh chọn đáp án sai.
  Future<void> playWrong() async {
    if (_isMuted) return;
    await _sfxPlayer.stop();
    await _sfxPlayer.play(AssetSource('audio/wrong.mp3'));
  }

  /// Phát âm thanh khi đạt mốc an toàn.
  Future<void> playMilestone() async {
    if (_isMuted) return;
    await _sfxPlayer.stop();
    await _sfxPlayer.play(AssetSource('audio/milestone.ogg'));
  }

  // ─── Bật/Tắt âm thanh ────────────────────────────────────────

  /// Bật/tắt tất cả âm thanh.
  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    if (_isMuted) {
      await _bgPlayer.setVolume(0);
      await _sfxPlayer.setVolume(0);
    } else {
      await _bgPlayer.setVolume(1);
      await _sfxPlayer.setVolume(1);
    }
  }

  /// Giải phóng tài nguyên khi thoát app.
  Future<void> dispose() async {
    await _bgPlayer.dispose();
    await _sfxPlayer.dispose();
  }
}
