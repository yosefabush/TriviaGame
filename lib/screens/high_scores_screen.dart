import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../widgets/common.dart';

/// Top 5 scores (the original `HighstRecords` window).
class HighScoresScreen extends StatelessWidget {
  const HighScoresScreen({super.key});

  static String _date(DateTime? d) => d == null
      ? ''
      : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scores = AppScope.of(context).players.topScores(limit: 5);
    return GameScaffold(
      title: s.top5,
      child: scores.isEmpty
          ? Text(s.noScoresYet, textAlign: TextAlign.center)
          : Card(
              child: Column(
                children: [
                  for (final (i, r) in scores.indexed)
                    ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(r.userName),
                      subtitle: Text(_date(r.date)),
                      trailing: Text('${r.score}',
                          style: Theme.of(context).textTheme.titleLarge),
                    ),
                ],
              ),
            ),
    );
  }
}
