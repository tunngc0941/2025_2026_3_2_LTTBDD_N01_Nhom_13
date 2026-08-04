import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/question.dart';

class QuestionService {
  static const String _viPath =
      'assets/questions/question_vi.json';

  static const String _enPath =
      'assets/questions/question_en.json';

  Future<List<Question>> loadQuestions(String langCode) async {
    final path = langCode.toLowerCase() == 'vi'
        ? _viPath
        : _enPath;

    final jsonString = await rootBundle.loadString(path);

    final List<dynamic> data = jsonDecode(jsonString);

    return data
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
    final questions = await loadQuestions(langCode);

    final pools = {
      'easy': <Question>[],
      'medium': <Question>[],
      'hard': <Question>[],
      'nightmare': <Question>[],
    };


    for (final question in questions) {
      final level = question.difficulty.toLowerCase();

      if (pools.containsKey(level)) {
        pools[level]!.add(question);
      } else {
        pools['easy']!.add(question);
      }
    }


    for (final pool in pools.values) {
      pool.shuffle();
    }


    return [
      ...pools['easy']!.take(5),
      ...pools['medium']!.take(4),
      ...pools['hard']!.take(4),
      ...pools['nightmare']!.take(2),
    ];
  }
}