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

/// Các câu mốc an toàn (index 0-based).
const List<int> kSafeHavenIndices = [4, 9];


class GameProvider extends ChangeNotifier {
  final QuestionService _questionService = QuestionService();


  // ================= STATE =================

  GameStatus _status = GameStatus.idle;

  List<Question> _questions = [];

  int _currentIndex = 0;

  int? _selectedAnswerIndex;

  String _langCode = 'vi';


  // ================= HELPERS =================

  bool _usedFiftyFifty = false;

  bool _usedPhoneAFriend = false;

  bool _usedAudiencePoll = false;

  List<int> _hiddenOptions = [];


  // ================= GETTERS =================


  GameStatus get status => _status;

  List<Question> get questions => _questions;

  int get currentIndex => _currentIndex;

  int? get selectedAnswerIndex => _selectedAnswerIndex;

  String get langCode => _langCode;


  bool get usedFiftyFifty => _usedFiftyFifty;

  bool get usedPhoneAFriend => _usedPhoneAFriend;

  bool get usedAudiencePoll => _usedAudiencePoll;

  List<int> get hiddenOptions => _hiddenOptions;


  Question? get currentQuestion {
    if (_currentIndex >= _questions.length) {
      return null;
    }

    return _questions[_currentIndex];
  }


  /// Tiền thưởng hiện tại.
  String get currentPrize {
    final index = _currentIndex.clamp(
      0,
      kMoneyLadder.length - 1,
    );

    return kMoneyLadder[index];
  }


  /// Tiền đảm bảo khi thua.
  String get guaranteedPrize {
    for (int i = kSafeHavenIndices.length - 1; i >= 0; i--) {
      if (_currentIndex > kSafeHavenIndices[i]) {
        return kMoneyLadder[kSafeHavenIndices[i]];
      }
    }

    return '0 đ';
  }


  bool get isLastQuestion {
    return _questions.isNotEmpty &&
        _currentIndex == _questions.length - 1;
  }



  // ================= GAME START =================


  Future<void> startGame(String langCode) async {
    _langCode = langCode;

    _status = GameStatus.loading;

    _resetGameState();

    notifyListeners();


    try {
      _questions =
          await _questionService.getRandom15Questions(langCode);

      _status = GameStatus.playing;

    } catch (_) {

      _status = GameStatus.idle;
    }


    notifyListeners();
  }



  // ================= ANSWER =================


  bool selectAnswer(int index) {

    if (_status != GameStatus.playing) {
      return false;
    }


    _selectedAnswerIndex = index;

    _status = GameStatus.answered;


    notifyListeners();


    return index == currentQuestion?.correctAnswerIndex;
  }



  void nextQuestion() {

    if (_status != GameStatus.answered) {
      return;
    }


    if (isLastQuestion) {

      _status = GameStatus.finished;

      notifyListeners();

      return;
    }


    _currentIndex++;

    _selectedAnswerIndex = null;

    _hiddenOptions.clear();

    _status = GameStatus.playing;


    notifyListeners();
  }



  void triggerGameOver() {

    _status = GameStatus.gameOver;

    notifyListeners();
  }



  void walkAway() {

    _status = GameStatus.finished;

    notifyListeners();
  }



  // ================= 50:50 =================


  void useFiftyFifty() {

    final question = currentQuestion;


    if (_usedFiftyFifty || question == null) {
      return;
    }


    _usedFiftyFifty = true;


    final wrongAnswers = List.generate(
      question.options.length,
      (index) => index,
    )
      ..remove(question.correctAnswerIndex)
      ..shuffle();



    _hiddenOptions =
        wrongAnswers.take(2).toList();


    notifyListeners();
  }



  // ================= PHONE =================


  void usePhoneAFriend() {

    if (_usedPhoneAFriend) {
      return;
    }


    _usedPhoneAFriend = true;

    notifyListeners();
  }



  // ================= AUDIENCE =================


  void useAudiencePoll() {

    if (_usedAudiencePoll) {
      return;
    }


    _usedAudiencePoll = true;

    notifyListeners();
  }



  Map<int, int> generateAudienceData() {

    final question = currentQuestion;


    if (question == null) {
      return {};
    }


    final correct =
        question.correctAnswerIndex;


    final count =
        question.options.length;


    final result = <int, int>{};


    int remaining = 100;


    final correctPercent =
        45 +
        (25 *
                (1 - _currentIndex / 15))
            .round();


    result[correct] = correctPercent;


    remaining -= correctPercent;



    final wrongIndexes = List.generate(
      count,
      (i) => i,
    )..remove(correct);



    for (int i = 0; i < wrongIndexes.length; i++) {

      final index = wrongIndexes[i];


      if (i == wrongIndexes.length - 1) {

        result[index] = remaining;

      } else {

        final percent =
            (remaining /
                    (wrongIndexes.length - i))
                .round();


        result[index] = percent;

        remaining -= percent;
      }
    }


    return result;
  }




  // ================= RESET =================


  void reset() {

    _status = GameStatus.idle;

    _questions = [];

    _resetGameState();


    notifyListeners();
  }



  void _resetGameState() {

    _currentIndex = 0;

    _selectedAnswerIndex = null;

    _hiddenOptions = [];


    _usedFiftyFifty = false;

    _usedPhoneAFriend = false;

    _usedAudiencePoll = false;
  }
}