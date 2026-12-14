import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../game/game_session.dart';
import '../l10n/strings.dart';
import '../models/question.dart';
import '../widgets/common.dart';

/// Plays [session] for [playerName]. Completes with the finished session, or
/// null when the player quit.
Future<GameSession?> playQuiz(
    BuildContext context, GameSession session, String playerName) {
  return Navigator.of(context).push<GameSession>(MaterialPageRoute(
    builder: (_) => QuizScreen(session: session, playerName: playerName),
  ));
}

/// One question at a time (the original `FormClass` window).
///
/// After the player confirms an answer the correct option is revealed and the
/// button turns into "next".
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.session, required this.playerName});

  final GameSession session;
  final String playerName;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _openAnswer = TextEditingController();
  int? _selected;
  AnswerResult? _result;
  late Question _question = widget.session.current;

  GameSession get _session => widget.session;

  @override
  void dispose() {
    _openAnswer.dispose();
    super.dispose();
  }

  void _submit() {
    final s = S.of(context);
    final Object answer;
    if (_question is OpenQuestion) {
      if (_openAnswer.text.trim().isEmpty) {
        showMessage(context, s.didNotChooseAnswer);
        return;
      }
      answer = _openAnswer.text;
    } else {
      if (_selected == null) {
        showMessage(context, s.didNotChooseAnswer);
        return;
      }
      answer = _selected!;
    }
    final result = _session.answer(answer);
    if (result.correct) AppScope.read(context).audio.playCorrect();
    setState(() => _result = result);
  }

  void _next() {
    if (_session.isFinished) {
      Navigator.of(context).pop(_session);
      return;
    }
    setState(() {
      _question = _session.current;
      _selected = null;
      _result = null;
      _openAnswer.clear();
    });
  }

  Future<void> _quit() async {
    if (await confirm(context, S.of(context).areYouSureExit) && mounted) {
      Navigator.of(context).pop();
    }
  }

  List<String> _options(S s) => switch (_question) {
        MultipleChoiceQuestion q => q.options,
        TrueFalseQuestion _ => [s.trueLabel, s.falseLabel],
        OpenQuestion _ => const [],
      };

  int? get _correctIndex => switch (_question) {
        MultipleChoiceQuestion q => q.correctIndex,
        TrueFalseQuestion q => q.correctIndex,
        OpenQuestion _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final answered = _result != null;
    // Index of the question on screen: the session has already advanced once
    // the answer is revealed.
    final number = answered ? _session.index : _session.index + 1;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _quit();
      },
      child: GameScaffold(
        title: widget.playerName,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(s.questionOf(number, _session.total))),
                Text('${s.points}: ${_session.score}  ·  '
                    '${s.level}: ${s.levelName(_session.level)}'),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: number / _session.total),
            const SizedBox(height: 24),
            Text(
              _question.text,
              key: const Key('quiz.question'),
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (_question is OpenQuestion)
              TextField(
                key: const Key('quiz.open'),
                controller: _openAnswer,
                enabled: !answered,
                autofocus: true,
                decoration: InputDecoration(labelText: s.typeYourAnswer),
                onSubmitted: (_) => answered ? null : _submit(),
              )
            else
              for (final (i, text) in _options(s).indexed)
                _OptionTile(
                  key: Key('quiz.option.$i'),
                  text: text,
                  selected: _selected == i,
                  state: !answered
                      ? _OptionState.open
                      : i == _correctIndex
                          ? _OptionState.correct
                          : i == _selected
                              ? _OptionState.wrong
                              : _OptionState.disabled,
                  onTap: () => setState(() => _selected = i),
                ),
            if (answered) ...[
              gap,
              Text(
                _result!.correct ? s.correct : s.wrong,
                key: const Key('quiz.feedback'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: _result!.correct ? Colors.greenAccent : Colors.redAccent,
                ),
              ),
              if (!_result!.correct && _question is OpenQuestion)
                Text(
                  s.correctAnswerWas((_question as OpenQuestion).answer),
                  textAlign: TextAlign.center,
                ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                OutlinedButton(onPressed: _quit, child: Text(s.exit)),
                const Spacer(),
                FilledButton(
                  key: const Key('quiz.ok'),
                  onPressed: answered ? _next : _submit,
                  child: Text(answered
                      ? (_session.isFinished ? s.finish : s.next)
                      : s.ok),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _OptionState { open, correct, wrong, disabled }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.text,
    required this.selected,
    required this.state,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color? color, IconData icon) = switch (state) {
      _OptionState.correct => (Colors.green.shade700, Icons.check_circle),
      _OptionState.wrong => (Colors.red.shade700, Icons.cancel),
      _ => (
          selected ? scheme.primaryContainer : null,
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        ),
    };
    return Card(
      color: color,
      child: ListTile(
        leading: Icon(icon),
        title: Text(text),
        onTap: state == _OptionState.open ? onTap : null,
      ),
    );
  }
}
