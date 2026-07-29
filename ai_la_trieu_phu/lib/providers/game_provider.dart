import 'package:flutter/material.dart';

import '../data/models/question.dart';
import '../data/services/question_service.dart';

/// Các trạng thái có thể của game.
enum GameStatus { idle, loading, playing, answered, finished, gameOver }

/// Danh sách mốc tiền thưởng theo từng câu (1-15).
const List<String> kMoneyLadder = [
  '1.000.000 đ',
  '2.000.000 đ',
  '3.000.000 đ',
  '5.000.000 đ',
  '10.000.000 đ',
  '20.000.000 đ',
  '40.000.000 đ',
  '80.000.000 đ',
  '150.000.000 đ',
  '300.000.000 đ',
  '500.000.000 đ',
  '700.000.000 đ',
  '1.000.000.000 đ',
  '5.000.000.000 đ',
  '15.000.000.000 đ',
];

/// Các chỉ số câu mốc an toàn (index 0-based: câu 5 và câu 10).
const List<int> kSafeHavenIndices = [4, 9];

class GameProvider extends ChangeNotifier {
  final QuestionService _questionService = QuestionService();

  // ─── Trạng thái game ────────────────────────────────────────
  GameStatus _status = GameStatus.idle;
  List<Question> _questions = [];
  int _currentIndex = 0;
  int? _selectedAnswerIndex;
  String _langCode = 'vi';

  // ─── Trợ giúp ───────────────────────────────────────────────
  bool _usedFiftyFifty = false;
  bool _usedPhoneAFriend = false;
  bool _usedAudiencePoll = false;
  List<int> _hiddenOptions = []; // index các đáp án bị ẩn bởi 50:50

  // ─── Getters ─────────────────────────────────────────────────
  GameStatus get status => _status;
  List<Question> get questions => _questions;
  int get currentIndex => _currentIndex;
  int? get selectedAnswerIndex => _selectedAnswerIndex;
  String get langCode => _langCode;

  bool get usedFiftyFifty => _usedFiftyFifty;
  bool get usedPhoneAFriend => _usedPhoneAFriend;
  bool get usedAudiencePoll => _usedAudiencePoll;
  List<int> get hiddenOptions => _hiddenOptions;

  Question? get currentQuestion =>
      _questions.isNotEmpty && _currentIndex < _questions.length
          ? _questions[_currentIndex]
          : null;

  /// Số tiền hiện tại (câu đang trả lời).
  String get currentPrize =>
      _currentIndex < kMoneyLadder.length
          ? kMoneyLadder[_currentIndex]
          : kMoneyLadder.last;

  /// Số tiền đảm bảo nếu thua (theo mốc an toàn đã qua).
  String get guaranteedPrize {
    for (int i = kSafeHavenIndices.length - 1; i >= 0; i--) {
      if (_currentIndex > kSafeHavenIndices[i]) {
        return kMoneyLadder[kSafeHavenIndices[i]];
      }
    }
    return '0 đ';
  }

  bool get isLastQuestion => _currentIndex == _questions.length - 1;

  // ─── Khởi động game ─────────────────────────────────────────

  /// Bắt đầu game mới: load câu hỏi theo ngôn ngữ.
  Future<void> startGame(String langCode) async {
    _langCode = langCode;
    _status = GameStatus.loading;
    _currentIndex = 0;
    _selectedAnswerIndex = null;
    _hiddenOptions = [];
    _usedFiftyFifty = false;
    _usedPhoneAFriend = false;
    _usedAudiencePoll = false;
    notifyListeners();

    try {
      _questions = await _questionService.getRandom15Questions(langCode);
      _status = GameStatus.playing;
    } catch (e) {
      _status = GameStatus.idle;
    }
    notifyListeners();
  }

  // ─── Trả lời câu hỏi ────────────────────────────────────────

  /// Người dùng chọn đáp án [index]. Trả về true nếu đúng.
  bool selectAnswer(int index) {
    if (_status != GameStatus.playing) return false;
    _selectedAnswerIndex = index;
    _status = GameStatus.answered;
    notifyListeners();
    return index == currentQuestion?.correctAnswerIndex;
  }

  /// Chuyển sang câu tiếp theo sau khi đã trả lời đúng.
  void nextQuestion() {
    if (_status != GameStatus.answered) return;
    if (isLastQuestion) {
      _status = GameStatus.finished;
      notifyListeners();
      return;
    }
    _currentIndex++;
    _selectedAnswerIndex = null;
    _hiddenOptions = [];
    _status = GameStatus.playing;
    notifyListeners();
  }

  /// Kết thúc game khi trả lời sai.
  void triggerGameOver() {
    _status = GameStatus.gameOver;
    notifyListeners();
  }

  /// Bỏ cuộc (walk away).
  void walkAway() {
    _status = GameStatus.finished;
    notifyListeners();
  }

  // ─── Trợ giúp 50:50 ─────────────────────────────────────────

  /// Loại bỏ 2 đáp án sai, giữ lại 1 đáp án sai + 1 đúng.
  void useFiftyFifty() {
    if (_usedFiftyFifty || currentQuestion == null) return;
    _usedFiftyFifty = true;

    final correct = currentQuestion!.correctAnswerIndex;
    final wrongs = List<int>.generate(
      currentQuestion!.options.length,
      (i) => i,
    ).where((i) => i != correct).toList()..shuffle();

    // Ẩn 2 đáp án sai đầu tiên
    _hiddenOptions = wrongs.take(2).toList();
    notifyListeners();
  }

  // ─── Trợ giúp Gọi bạn ───────────────────────────────────────

  /// Đánh dấu đã dùng trợ giúp gọi bạn.
  void usePhoneAFriend() {
    if (_usedPhoneAFriend) return;
    _usedPhoneAFriend = true;
    notifyListeners();
  }

  // ─── Trợ giúp Hỏi ý kiến khán giả ──────────────────────────

  /// Đánh dấu đã dùng trợ giúp hỏi khán giả.
  void useAudiencePoll() {
    if (_usedAudiencePoll) return;
    _usedAudiencePoll = true;
    notifyListeners();
  }

  /// Tạo phân phối % khán giả (giả lập), câu đúng luôn cao nhất.
  Map<int, int> generateAudienceData() {
    final correct = currentQuestion?.correctAnswerIndex ?? 0;
    final n = currentQuestion?.options.length ?? 4;
    final result = <int, int>{};
    int remaining = 100;
    // Câu đúng nhận 45-70%
    final correctPct = 45 + (25 * (1 - _currentIndex / 15)).round();
    result[correct] = correctPct;
    remaining -= correctPct;
    for (int i = 0; i < n; i++) {
      if (i == correct) continue;
      if (i == n - 1 || (i == n - 2 && n == 4)) {
        result[i] = remaining;
      } else {
        final pct = (remaining / (n - 1 - result.length + 1)).round();
        result[i] = pct;
        remaining -= pct;
      }
    }
    return result;
  }

  // ─── Reset ───────────────────────────────────────────────────

  /// Đặt lại về trạng thái ban đầu.
  void reset() {
    _status = GameStatus.idle;
    _questions = [];
    _currentIndex = 0;
    _selectedAnswerIndex = null;
    _hiddenOptions = [];
    _usedFiftyFifty = false;
    _usedPhoneAFriend = false;
    _usedAudiencePoll = false;
    notifyListeners();
  }
}
