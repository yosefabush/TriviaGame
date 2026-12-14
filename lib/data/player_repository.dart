import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/player.dart';

/// Why an account operation failed. Screens map these to localized text.
enum AccountError {
  emptyField,
  numericUserName,
  passwordTooShort,
  passwordsDoNotMatch,
  userNameTaken,
  wrongCredentials,
}

class AccountException implements Exception {
  const AccountException(this.error);
  final AccountError error;

  @override
  String toString() => 'AccountException($error)';
}

const int minPasswordLength = 4;

/// Accounts and high scores, stored on the device.
///
/// Replaces the `tblusers` / `tblrecords` MySQL tables. Passwords are stored
/// as salted SHA-256 hashes rather than plain text.
class PlayerRepository {
  PlayerRepository(this._prefs);

  static Future<PlayerRepository> open() async =>
      PlayerRepository(await SharedPreferences.getInstance());

  static const _usersKey = 'trivia.users';
  static const _recordsKey = 'trivia.records';

  final SharedPreferences _prefs;

  // ---- storage helpers -------------------------------------------------

  List<Map<String, dynamic>> _readUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _writeUsers(List<Map<String, dynamic>> users) =>
      _prefs.setString(_usersKey, jsonEncode(users));

  Map<String, dynamic> _readRecords() {
    final raw = _prefs.getString(_recordsKey);
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _writeRecords(Map<String, dynamic> records) =>
      _prefs.setString(_recordsKey, jsonEncode(records));

  static String _newSalt() {
    final rnd = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => rnd.nextInt(256)));
  }

  static String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Map<String, dynamic>? _findByName(List<Map<String, dynamic>> users, String name) {
    final key = name.trim().toLowerCase();
    for (final u in users) {
      if ((u['userName'] as String).toLowerCase() == key) return u;
    }
    return null;
  }

  static Player _toPlayer(Map<String, dynamic> u) =>
      Player(id: u['id'] as int, userName: u['userName'] as String);

  // ---- validation ------------------------------------------------------

  static void validate(String userName, String password, String confirm) {
    if (userName.trim().isEmpty || password.isEmpty || confirm.isEmpty) {
      throw const AccountException(AccountError.emptyField);
    }
    if (int.tryParse(userName.trim()) != null) {
      throw const AccountException(AccountError.numericUserName);
    }
    if (password.length < minPasswordLength) {
      throw const AccountException(AccountError.passwordTooShort);
    }
    if (password != confirm) {
      throw const AccountException(AccountError.passwordsDoNotMatch);
    }
  }

  // ---- public API ------------------------------------------------------

  Future<Player> signUp(String userName, String password, String confirm) async {
    validate(userName, password, confirm);
    final users = _readUsers();
    if (_findByName(users, userName) != null) {
      throw const AccountException(AccountError.userNameTaken);
    }
    final nextId = users.fold<int>(0, (m, u) => max(m, u['id'] as int)) + 1;
    final salt = _newSalt();
    final user = {
      'id': nextId,
      'userName': userName.trim(),
      'salt': salt,
      'hash': _hash(salt, password),
    };
    users.add(user);
    await _writeUsers(users);
    return _toPlayer(user);
  }

  Future<Player> logIn(String userName, String password) async {
    if (userName.trim().isEmpty || password.isEmpty) {
      throw const AccountException(AccountError.emptyField);
    }
    final user = _findByName(_readUsers(), userName);
    if (user == null || _hash(user['salt'] as String, password) != user['hash']) {
      throw const AccountException(AccountError.wrongCredentials);
    }
    return _toPlayer(user);
  }

  /// Changes the user name and password of [player].
  Future<Player> updateProfile(
      Player player, String userName, String password, String confirm) async {
    validate(userName, password, confirm);
    final users = _readUsers();
    final other = _findByName(users, userName);
    if (other != null && other['id'] != player.id) {
      throw const AccountException(AccountError.userNameTaken);
    }
    final user = users.firstWhere((u) => u['id'] == player.id);
    final salt = _newSalt();
    user
      ..['userName'] = userName.trim()
      ..['salt'] = salt
      ..['hash'] = _hash(salt, password);
    await _writeUsers(users);
    return _toPlayer(user);
  }

  /// The best score of [player], 0 if they never finished a game.
  int bestScore(Player player) {
    final rec = _readRecords()['${player.id}'] as Map<String, dynamic>?;
    return (rec?['score'] as int?) ?? 0;
  }

  /// Stores [score] if it beats the player's best. Returns true when it did.
  Future<bool> submitScore(Player player, int score, {DateTime? now}) async {
    if (score <= bestScore(player)) return false;
    final records = _readRecords();
    records['${player.id}'] = {
      'score': score,
      'date': (now ?? DateTime.now()).toIso8601String(),
    };
    await _writeRecords(records);
    return true;
  }

  /// The [limit] best scores across all players, highest first.
  List<ScoreRecord> topScores({int limit = 5}) {
    final names = {for (final u in _readUsers()) '${u['id']}': u['userName'] as String};
    final list = <ScoreRecord>[
      for (final e in _readRecords().entries)
        if (names.containsKey(e.key))
          ScoreRecord(
            userName: names[e.key]!,
            score: (e.value as Map)['score'] as int,
            date: DateTime.tryParse((e.value as Map)['date'] as String? ?? ''),
          ),
    ]..sort((a, b) => b.score.compareTo(a.score));
    return list.take(limit).toList();
  }
}
