class Question {
  const Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.difficulty,
    this.explanation,
  });

  final int id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String difficulty;
  final String? explanation;

  factory Question.fromJson(Map<String, dynamic> json) {
    final difficulty = _normalizeDifficulty(json['difficulty']);

    final correctIndex =
        json['correctAnswerIndex'] ??
        json['correct_index'] ??
        json['correctIndex'];

    return Question(
      id: _toInt(json['id']),
      question: json['question']?.toString() ?? '',
      options: (json['options'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      correctAnswerIndex: _toInt(correctIndex),
      difficulty: difficulty,
      explanation: json['explanation']?.toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _normalizeDifficulty(dynamic value) {
    switch ((value ?? '').toString().toLowerCase()) {
      case 'medium':
        return 'medium';
      case 'hard':
        return 'hard';
      case 'nightmare':
        return 'nightmare';
      default:
        return 'easy';
    }
  }
}