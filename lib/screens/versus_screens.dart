import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../widgets/common.dart';

/// Shown between the two players' turns so the second player doesn't see the
/// first player's answers. Pops with true when the next player is ready.
class HandOffScreen extends StatelessWidget {
  const HandOffScreen({super.key, required this.nextPlayer});

  final String nextPlayer;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return GameScaffold(
      title: s.passDevice,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.swap_horiz, size: 96),
          Text(
            s.turnOf(nextPlayer),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 32),
          FilledButton(
            key: const Key('handoff.ready'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.ready),
          ),
        ],
      ),
    );
  }
}

/// Result of a 1 vs 1 game.
class VersusResultScreen extends StatelessWidget {
  const VersusResultScreen({
    super.key,
    required this.player1,
    required this.score1,
    required this.player2,
    required this.score2,
  });

  final String player1;
  final int score1;
  final String player2;
  final int score2;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = Theme.of(context).textTheme;
    final headline = score1 == score2
        ? s.draw
        : s.wins(score1 > score2 ? player1 : player2);
    return GameScaffold(
      title: s.gameOver,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.emoji_events, size: 80),
          Text(headline,
              key: const Key('versus.headline'),
              textAlign: TextAlign.center,
              style: text.headlineMedium),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Text(player1),
                  trailing: Text('$score1', style: text.titleLarge),
                ),
                ListTile(
                  title: Text(player2),
                  trailing: Text('$score2', style: text.titleLarge),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.newGame),
          ),
        ],
      ),
    );
  }
}
