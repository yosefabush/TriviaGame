/// Question types supported by the game.
///
/// Mirrors the original Java hierarchy (`Question`, `AmricanQuestion`,
/// `TrueFalseQuestion`, `OpenQuestion`) as a sealed class so that every
/// screen is forced to handle each kind.
sealed class Question {
  const Question({
    required this.id,
    required this.text,
    required this.points,
    required this.level,
  });

  final int id;
  final String text;

  /// Points awarded for a correct answer.
  final int points;

  /// Difficulty level, 1..3.
  final int level;

  /// Returns true when [answer] is correct.
  ///
  /// For choice questions [answer] is the zero-based index of the chosen
  /// option (an [int]); for open questions it is the typed text (a [String]).
  bool isCorrect(Object answer);

  factory Question.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final text = json['question'] as String;
    final points = json['points'] as int;
    final level = json['level'] as int;
    final type = json['type'] as String;
    switch (type) {
      case 'multiple':
        return MultipleChoiceQuestion(
          id: id,
          text: text,
          points: points,
          level: level,
          options: List<String>.from(json['options'] as List),
          correctIndex: json['correct'] as int,
        );
      case 'truefalse':
        return TrueFalseQuestion(
          id: id,
          text: text,
          points: points,
          level: level,
          isTrue: json['answer'] as bool,
        );
      case 'open':
        return OpenQuestion(
          id: id,
          text: text,
          points: points,
          level: level,
          answer: json['answer'] as String,
        );
      default:
        throw FormatException('Unknown question type "$type" (id $id)');
    }
  }
}

/// Four-option multiple choice ("American") question.
final class MultipleChoiceQuestion extends Question {
  MultipleChoiceQuestion({
    required super.id,
    required super.text,
    required super.points,
    required super.level,
    required this.options,
    required this.correctIndex,
  }) {
    if (correctIndex < 0 || correctIndex >= options.length) {
      throw ArgumentError.value(correctIndex, 'correctIndex',
          'out of range for ${options.length} options (question $id)');
    }
  }

  final List<String> options;
  final int correctIndex;

  @override
  bool isCorrect(Object answer) => answer is int && answer == correctIndex;
}

/// True / false question. Option 0 is "True", option 1 is "False".
final class TrueFalseQuestion extends Question {
  const TrueFalseQuestion({
    required super.id,
    required super.text,
    required super.points,
    required super.level,
    required this.isTrue,
  });

  final bool isTrue;

  int get correctIndex => isTrue ? 0 : 1;

  @override
  bool isCorrect(Object answer) => answer is int && answer == correctIndex;
}

/// Free-text question; compared case-insensitively, ignoring surrounding
/// whitespace.
final class OpenQuestion extends Question {
  const OpenQuestion({
    required super.id,
    required super.text,
    required super.points,
    required super.level,
    required this.answer,
  });

  final String answer;

  @override
  bool isCorrect(Object answer) =>
      answer is String &&
      answer.trim().toLowerCase() == this.answer.trim().toLowerCase();
}
