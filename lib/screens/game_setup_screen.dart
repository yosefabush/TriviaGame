import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/player_repository.dart';
import '../game/game_session.dart';
import '../l10n/strings.dart';
import '../models/question.dart';
import '../widgets/common.dart';
import 'quiz_screen.dart';
import 'summary_screen.dart';
import 'versus_screens.dart';

/// Choose level and number of questions, then play (the original
/// `OpenScreen`). With [versus] it sets up a two-player game on one device.
class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key, required this.versus});

  final bool versus;

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  late final Future<List<Question>> _bank = AppScope.read(context).questions.loadAll();
  final _player2 = TextEditingController();
  int _level = anyLevel;
  int? _count;

  @override
  void dispose() {
    _player2.dispose();
    super.dispose();
  }

  Future<void> _start(List<Question> bank, int count) async {
    final s = S.of(context);
    final state = AppScope.read(context);
    final player = state.player!;

    if (!widget.versus) {
      final session = GameSession.random(bank, count: count, level: _level);
      final finished = await playQuiz(context, session, player.userName);
      if (finished == null || !mounted) return;
      final isHighScore = await state.players.submitScore(player, finished.score);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => SummaryScreen(session: finished, newHighScore: isHighScore),
      ));
      return;
    }

    final name2 = _player2.text.trim();
    if (name2.isEmpty) {
      showMessage(context, s.accountError(AccountError.emptyField));
      return;
    }
    // Both players get the same questions so the scores are comparable.
    final first = GameSession.random(bank, count: count, level: _level);
    final p1 = await playQuiz(context, first, player.userName);
    if (p1 == null || !mounted) return;
    final ready = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => HandOffScreen(nextPlayer: name2),
    ));
    if (ready != true || !mounted) return;
    final p2 = await playQuiz(context, GameSession(first.questions, level: _level), name2);
    if (p2 == null || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => VersusResultScreen(
        player1: player.userName,
        score1: p1.score,
        player2: name2,
        score2: p2.score,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final best = state.players.bestScore(state.player!);
    return GameScaffold(
      title: widget.versus ? s.oneVsOne : s.singlePlayer,
      child: FutureBuilder<List<Question>>(
        future: _bank,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Text('${snapshot.error}');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final bank = snapshot.data!;
          final available = questionsForLevel(bank, _level).length;
          // Default to every available question, like the original combo box.
          final int? count = available == 0 ? null : (_count ?? available).clamp(1, available);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.versus) ...[
                RankBadge(bestScore: best),
                Text('${s.bestScore} $best', textAlign: TextAlign.center),
                gap,
              ],
              DropdownButtonFormField<int>(
                key: const Key('setup.level'),
                initialValue: _level,
                decoration: InputDecoration(labelText: s.chooseLevel),
                items: [
                  for (final l in const [anyLevel, 1, 2, 3])
                    DropdownMenuItem(value: l, child: Text(s.levelName(l))),
                ],
                onChanged: (l) => setState(() {
                  _level = l!;
                  _count = null; // reset to "all available" for the new level
                }),
              ),
              gap,
              DropdownButtonFormField<int>(
                key: ValueKey('setup.count.$_level'),
                initialValue: count,
                decoration: InputDecoration(labelText: s.howManyQuestions),
                items: [
                  for (var i = 1; i <= available; i++)
                    DropdownMenuItem(value: i, child: Text('$i')),
                ],
                onChanged: (c) => setState(() => _count = c),
              ),
              if (available == 0) ...[gap, Text(s.noQuestions)],
              if (widget.versus) ...[
                gap,
                TextField(
                  key: const Key('setup.player2'),
                  controller: _player2,
                  decoration: InputDecoration(labelText: s.player2Name),
                ),
              ],
              const SizedBox(height: 32),
              FilledButton.icon(
                key: const Key('setup.start'),
                icon: const Icon(Icons.play_arrow),
                label: Text(s.startGame),
                onPressed: count == null ? null : () => _start(bank, count),
              ),
            ],
          );
        },
      ),
    );
  }
}
