import 'package:material_ui/material_ui.dart';

import '../game/game_session.dart';
import '../l10n/strings.dart';
import '../widgets/common.dart';

/// End-of-game summary (the original `TotalSummry` window).
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.session, required this.newHighScore});

  final GameSession session;
  final bool newHighScore;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = Theme.of(context).textTheme;
    return GameScaffold(
      title: s.gameOver,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(newHighScore ? Icons.emoji_events : Icons.sports_score, size: 80),
          Text(
            newHighScore ? s.newHighScore : s.youCanDoBetter,
            key: const Key('summary.headline'),
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.check, color: Colors.greenAccent),
                  title: Text(s.correctAnswers),
                  trailing: Text('${session.correctCount}', style: text.titleLarge),
                ),
                ListTile(
                  leading: const Icon(Icons.close, color: Colors.redAccent),
                  title: Text(s.wrongAnswers),
                  trailing: Text('${session.wrongCount}', style: text.titleLarge),
                ),
                ListTile(
                  leading: const Icon(Icons.star),
                  title: Text(s.totalScore),
                  trailing: Text('${session.score}',
                      key: const Key('summary.score'), style: text.titleLarge),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('summary.newGame'),
            // Back to the setup screen to pick level and count again.
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.newGame),
          ),
        ],
      ),
    );
  }
}
