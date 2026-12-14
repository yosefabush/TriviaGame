import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trivia_game/data/question_repository.dart';
import 'package:trivia_game/game/game_session.dart';
import 'package:trivia_game/models/player.dart';
import 'package:trivia_game/models/question.dart';

List<Question> loadBank() =>
    QuestionRepository.parse(File('assets/data/questions.json').readAsStringSync());

void main() {
  group('question bank', () {
    test('bundled questions parse and ids are unique', () {
      final bank = loadBank();
      expect(bank, hasLength(11));
      expect(bank.map((q) => q.id).toSet(), hasLength(bank.length));
      expect(bank.whereType<MultipleChoiceQuestion>(), hasLength(6));
      expect(bank.whereType<TrueFalseQuestion>(), hasLength(4));
      expect(bank.whereType<OpenQuestion>(), hasLength(1));
      for (final q in bank) {
        expect(q.level, inInclusiveRange(1, 3));
        expect(q.points, greaterThan(0));
      }
    });

    test('unknown type is rejected', () {
      expect(
        () => QuestionRepository.parse(
            '[{"id":1,"type":"x","level":1,"points":1,"question":"?"}]'),
        throwsFormatException,
      );
    });

    test('out of range correct index is rejected', () {
      expect(
        () => QuestionRepository.parse('[{"id":1,"type":"multiple","level":1,'
            '"points":1,"question":"?","options":["a","b"],"correct":2}]'),
        throwsArgumentError,
      );
    });
  });

  group('answer checking', () {
    test('multiple choice', () {
      final q = MultipleChoiceQuestion(
          id: 1, text: '', points: 1, level: 1, options: ['a', 'b', 'c', 'd'], correctIndex: 2);
      expect(q.isCorrect(2), isTrue);
      expect(q.isCorrect(0), isFalse);
      expect(q.isCorrect('c'), isFalse);
    });

    test('true/false', () {
      const t = TrueFalseQuestion(id: 1, text: '', points: 1, level: 1, isTrue: true);
      const f = TrueFalseQuestion(id: 2, text: '', points: 1, level: 1, isTrue: false);
      expect(t.isCorrect(0), isTrue);
      expect(t.isCorrect(1), isFalse);
      expect(f.isCorrect(1), isTrue);
    });

    test('open answers ignore case and surrounding spaces', () {
      const q = OpenQuestion(id: 1, text: '', points: 1, level: 1, answer: 'Jerusalem');
      expect(q.isCorrect('  jerusalem '), isTrue);
      expect(q.isCorrect('Tel Aviv'), isFalse);
      expect(q.isCorrect(0), isFalse);
    });
  });

  group('GameSession', () {
    test('random picks distinct questions of the chosen level', () {
      final bank = loadBank();
      for (var seed = 0; seed < 20; seed++) {
        final s = GameSession.random(bank, count: 3, level: 2, random: Random(seed));
        expect(s.total, 3);
        expect(s.questions.every((q) => q.level == 2), isTrue);
        expect(s.questions.map((q) => q.id).toSet(), hasLength(3));
      }
    });

    test('count is clamped to what the level has', () {
      final bank = loadBank();
      final level3 = questionsForLevel(bank, 3).length;
      expect(GameSession.random(bank, count: 99, level: 3).total, level3);
      expect(GameSession.random(bank, count: 99).total, bank.length);
    });

    test('scores correct answers and counts wrong ones', () {
      final session = GameSession([
        MultipleChoiceQuestion(
            id: 1, text: '', points: 3, level: 2, options: ['a', 'b'], correctIndex: 1),
        const TrueFalseQuestion(id: 2, text: '', points: 5, level: 3, isTrue: false),
        const OpenQuestion(id: 3, text: '', points: 1, level: 1, answer: 'x'),
      ]);
      expect(session.answer(1).pointsEarned, 3);
      expect(session.answer(0).correct, isFalse);
      expect(session.isFinished, isFalse);
      expect(session.answer('X').correct, isTrue);
      expect(session.isFinished, isTrue);
      expect(session.score, 4);
      expect(session.correctCount, 2);
      expect(session.wrongCount, 1);
      expect(() => session.current, throwsStateError);
    });

    test('empty game is rejected', () {
      expect(() => GameSession(const []), throwsArgumentError);
    });
  });

  test('rank thresholds match the original game', () {
    expect(Rank.forScore(20), Rank.none);
    expect(Rank.forScore(21), Rank.knight);
    expect(Rank.forScore(31), Rank.dragon);
    expect(Rank.forScore(41), Rank.crown);
  });
}
