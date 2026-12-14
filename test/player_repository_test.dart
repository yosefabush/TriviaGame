import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_game/data/player_repository.dart';

Matcher throwsAccount(AccountError e) =>
    throwsA(isA<AccountException>().having((x) => x.error, 'error', e));

void main() {
  late PlayerRepository repo;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repo = PlayerRepository(prefs);
  });

  test('sign up then log in', () async {
    final p = await repo.signUp('alice', 'secret', 'secret');
    expect(p.id, 1);
    final again = await repo.logIn('ALICE', 'secret');
    expect(again.id, p.id);
    expect(again.userName, 'alice');
  });

  test('passwords are not stored in plain text', () async {
    await repo.signUp('alice', 'secret', 'secret');
    expect(prefs.getString('trivia.users'), isNot(contains('secret')));
  });

  test('sign up validation', () async {
    expect(repo.signUp('', 'secret', 'secret'), throwsAccount(AccountError.emptyField));
    expect(repo.signUp('123', 'secret', 'secret'), throwsAccount(AccountError.numericUserName));
    expect(repo.signUp('bob', 'abc', 'abc'), throwsAccount(AccountError.passwordTooShort));
    expect(repo.signUp('bob', 'secret', 'secreT'),
        throwsAccount(AccountError.passwordsDoNotMatch));
    await repo.signUp('bob', 'secret', 'secret');
    expect(repo.signUp('Bob', 'other1', 'other1'), throwsAccount(AccountError.userNameTaken));
  });

  test('wrong credentials', () async {
    await repo.signUp('alice', 'secret', 'secret');
    expect(repo.logIn('alice', 'nope!'), throwsAccount(AccountError.wrongCredentials));
    expect(repo.logIn('carol', 'secret'), throwsAccount(AccountError.wrongCredentials));
  });

  test('update profile changes name and password', () async {
    final alice = await repo.signUp('alice', 'secret', 'secret');
    await repo.signUp('bob', 'secret', 'secret');
    expect(repo.updateProfile(alice, 'bob', 'newpass', 'newpass'),
        throwsAccount(AccountError.userNameTaken));
    final updated = await repo.updateProfile(alice, 'alicia', 'newpass', 'newpass');
    expect(updated.id, alice.id);
    expect((await repo.logIn('alicia', 'newpass')).id, alice.id);
    expect(repo.logIn('alicia', 'secret'), throwsAccount(AccountError.wrongCredentials));
  });

  test('only a better score replaces the best score', () async {
    final alice = await repo.signUp('alice', 'secret', 'secret');
    expect(repo.bestScore(alice), 0);
    expect(await repo.submitScore(alice, 0), isFalse);
    expect(await repo.submitScore(alice, 7), isTrue);
    expect(await repo.submitScore(alice, 5), isFalse);
    expect(await repo.submitScore(alice, 7), isFalse);
    expect(repo.bestScore(alice), 7);
  });

  test('top scores are sorted and limited', () async {
    for (var i = 1; i <= 7; i++) {
      final p = await repo.signUp('player$i', 'secret', 'secret');
      await repo.submitScore(p, i * 2, now: DateTime(2026, 1, i));
    }
    final top = repo.topScores(limit: 5);
    expect(top.map((r) => r.score), [14, 12, 10, 8, 6]);
    expect(top.first.userName, 'player7');
    expect(top.first.date, DateTime(2026, 1, 7));
  });
}
