/// A registered player.
class Player {
  const Player({required this.id, required this.userName});

  final int id;
  final String userName;

  Player copyWith({String? userName}) =>
      Player(id: id, userName: userName ?? this.userName);
}

/// One row of the high score table.
class ScoreRecord {
  const ScoreRecord({
    required this.userName,
    required this.score,
    required this.date,
  });

  final String userName;
  final int score;
  final DateTime? date;
}

/// Badge shown next to a player's name, based on their best score.
/// Thresholds are the same as the original game.
enum Rank {
  none(null),
  knight('assets/images/knight.png'),
  dragon('assets/images/dragon.png'),
  crown('assets/images/crown.png');

  const Rank(this.asset);

  final String? asset;

  static Rank forScore(int bestScore) {
    if (bestScore > 40) return Rank.crown;
    if (bestScore > 30) return Rank.dragon;
    if (bestScore > 20) return Rank.knight;
    return Rank.none;
  }
}
