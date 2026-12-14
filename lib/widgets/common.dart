import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/player.dart';

/// Scaffold with the game's background image and a centered, width-limited
/// body so screens look right on phones and desktop alike.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: automaticallyImplyLeading,
        actions: [...actions, const LanguageButton()],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Color(0xB3000000), BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Switches between English and Hebrew.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return PopupMenuButton<Locale>(
      icon: const Icon(Icons.language),
      tooltip: S.of(context).language,
      initialValue: state.locale,
      onSelected: state.setLocale,
      itemBuilder: (_) => const [
        PopupMenuItem(value: Locale('en'), child: Text('English')),
        PopupMenuItem(value: Locale('he'), child: Text('עברית')),
      ],
    );
  }
}

/// Toggles background music.
class MusicButton extends StatelessWidget {
  const MusicButton({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return IconButton(
      tooltip: S.of(context).music,
      icon: Icon(state.musicOn ? Icons.music_note : Icons.music_off),
      onPressed: state.toggleMusic,
    );
  }
}

/// The knight / dragon / crown badge for a best score.
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.bestScore, this.size = 64});

  final int bestScore;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = Rank.forScore(bestScore).asset;
    if (asset == null) return const SizedBox.shrink();
    return Image.asset(asset, height: size);
  }
}

/// Yes/no dialog. Resolves to true only when "Yes" was pressed.
Future<bool> confirm(BuildContext context, String message) async {
  final s = S.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.no)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(s.yes)),
      ],
    ),
  );
  return result ?? false;
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

const gap = SizedBox(height: 16);
