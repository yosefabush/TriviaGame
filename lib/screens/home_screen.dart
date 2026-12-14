import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../widgets/common.dart';
import 'game_setup_screen.dart';
import 'high_scores_screen.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

/// Main menu after logging in (the original `SelectGame` window).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _logOut(BuildContext context) async {
    await AppScope.read(context).signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final player = state.player!;
    final best = state.players.bestScore(player);
    return GameScaffold(
      title: s.appTitle,
      automaticallyImplyLeading: false,
      actions: [
        const MusicButton(),
        IconButton(
          tooltip: s.about,
          icon: const Icon(Icons.info_outline),
          onPressed: () => showAboutDialog(
            context: context,
            applicationName: s.appTitle,
            applicationLegalese: s.aboutText,
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RankBadge(bestScore: best, size: 80),
          Text(
            s.welcome(player.userName),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text('${s.bestScore} $best', textAlign: TextAlign.center),
          const SizedBox(height: 32),
          FilledButton.icon(
            key: const Key('home.single'),
            icon: const Icon(Icons.person),
            label: Text(s.singlePlayer),
            onPressed: () => _open(context, const GameSetupScreen(versus: false)),
          ),
          gap,
          FilledButton.tonalIcon(
            key: const Key('home.versus'),
            icon: const Icon(Icons.people),
            label: Text(s.oneVsOne),
            onPressed: () => _open(context, const GameSetupScreen(versus: true)),
          ),
          gap,
          OutlinedButton.icon(
            icon: const Icon(Icons.emoji_events),
            label: Text(s.highScores),
            onPressed: () => _open(context, const HighScoresScreen()),
          ),
          gap,
          OutlinedButton.icon(
            icon: const Icon(Icons.edit),
            label: Text(s.editProfile),
            onPressed: () => _open(context, SignUpScreen(editing: player)),
          ),
          gap,
          TextButton.icon(
            icon: const Icon(Icons.logout),
            label: Text(s.logOut),
            onPressed: () => _logOut(context),
          ),
        ],
      ),
    );
  }
}
