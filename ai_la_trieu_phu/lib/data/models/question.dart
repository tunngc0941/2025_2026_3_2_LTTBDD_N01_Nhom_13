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
    final rawDifficulty = (json['difficulty'] ?? '')
        .toString()
        .toLowerCase();
    final normalizedDifficulty = switch (rawDifficulty) {
      'medium' => 'medium',
      'hard' => 'hard',
      'nightmare' => 'nightmare',
      _ => 'easy',
    };

    final options =
        (json['options'] as List<dynamic>? ?? [])
            .map((item) => item.toString())
            .toList();

    final correctAnswerIndex =
        json['correctAnswerIndex'] ??
        json['correct_index'] ??
        json['correctIndex'] ??
        0;

    return Question(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      question: json['question']?.toString() ?? '',
      options: options,
      correctAnswerIndex: correctAnswerIndex is int
          ? correctAnswerIndex
          : int.tryParse(correctAnswerIndex.toString()) ??
                0,
      difficulty: normalizedDifficulty,
      explanation: json['explanation']?.toString(),
    );
  }
}
