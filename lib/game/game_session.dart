import 'dart:math';

import '../models/question.dart';

/// Level value meaning "questions from every level" (the original "Rand").
const int anyLevel = 0;

/// Questions available for [level] ([anyLevel] means all of them).
List<Question> questionsForLevel(List<Question> all, int level) =>
    level == anyLevel ? List.of(all) : all.where((q) => q.level == level).toList();

/// The outcome of answering one question.
class AnswerResult {
  const AnswerResult({required this.correct, required this.pointsEarned});

  final bool correct;
  final int pointsEarned;
}

/// A single round of play: a fixed list of questions, asked in order, with
/// running score and correct/wrong counters.
///
/// Replaces the original `Game` + `FormClass` pair, which kept this state in
/// static fields and recursed by opening a new window per question.
class GameSession {
  GameSession(List<Question> questions, {this.level = anyLevel})
      : questions = List.unmodifiable(questions) {
    if (questions.isEmpty) {
      throw ArgumentError('A game needs at least one question');
    }
  }

  /// Picks [count] distinct random questions for [level].
  ///
  /// [count] is clamped to the number of available questions (the original
  /// looped forever when more questions were requested than existed).
  factory GameSession.random(
    List<Question> bank, {
    required int count,
    int level = anyLevel,
    Random? random,
  }) {
    final pool = questionsForLevel(bank, level)..shuffle(random ?? Random());
    return GameSession(pool.take(count).toList(), level: level);
  }

  final List<Question> questions;
  final int level;

  int _index = 0;
  int _score = 0;
  int _correct = 0;
  int _wrong = 0;

  int get index => _index;
  int get score => _score;
  int get correctCount => _correct;
  int get wrongCount => _wrong;
  int get total => questions.length;
  int get remaining => total - _index;
  bool get isFinished => _index >= total;

  Question get current {
    if (isFinished) throw StateError('Game is already finished');
    return questions[_index];
  }

  /// Records [answer] for the current question and advances.
  AnswerResult answer(Object answer) {
    final question = current;
    final correct = question.isCorrect(answer);
    final earned = correct ? question.points : 0;
    if (correct) {
      _correct++;
      _score += earned;
    } else {
      _wrong++;
    }
    _index++;
    return AnswerResult(correct: correct, pointsEarned: earned);
  }
}
