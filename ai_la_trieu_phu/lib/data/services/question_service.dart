import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/question.dart';

class QuestionService {
  static const String _viPath =
      'assets/questions/question_vi.json';
  static const String _enPath =
      'assets/questions/question_en.json';

  Future<List<Question>> loadQuestions(
    String langCode,
  ) async {
    final assetPath = langCode.toLowerCase() == 'vi'
        ? _viPath
        : _enPath;
    final jsonString = await rootBundle.loadString(
      assetPath,
    );
    final decoded = jsonDecode(jsonString) as List<dynamic>;

    return decoded
        .map(
          (item) => Question.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<List<Question>> getRandom15Questions(
    String langCode,
  ) async {
    final allQuestions = await loadQuestions(langCode);

    final categorizedQuestions = <String, List<Question>>{
      'easy': <Question>[],
      'medium': <Question>[],
      'hard': <Question>[],
      'nightmare': <Question>[],
    };

    for (final question in allQuestions) {
      final difficulty = question.difficulty.toLowerCase();
      if (categorizedQuestions.containsKey(difficulty)) {
        categorizedQuestions[difficulty]!.add(question);
      } else {
        categorizedQuestions['easy']!.add(question);
      }
    }

    final selectedQuestions = <Question>[];

    final easyPool = List<Question>.from(
      categorizedQuestions['easy']!,
    );
    final mediumPool = List<Question>.from(
      categorizedQuestions['medium']!,
    );
    final hardPool = List<Question>.from(
      categorizedQuestions['hard']!,
    );
    final nightmarePool = List<Question>.from(
      categorizedQuestions['nightmare']!,
    );

    easyPool.shuffle();
    mediumPool.shuffle();
    hardPool.shuffle();
    nightmarePool.shuffle();

    selectedQuestions.addAll(easyPool.take(5));
    selectedQuestions.addAll(mediumPool.take(4));
    selectedQuestions.addAll(hardPool.take(4));
    selectedQuestions.addAll(nightmarePool.take(2));

    return selectedQuestions;
  }
}
