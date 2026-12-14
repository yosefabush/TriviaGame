import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_game/app.dart';
import 'package:trivia_game/app_state.dart';
import 'package:trivia_game/data/player_repository.dart';
import 'package:trivia_game/data/question_repository.dart';
import 'package:trivia_game/services/audio_service.dart';

Future<AppState> makeState() async {
  SharedPreferences.setMockInitialValues({});
  return AppState(
    players: PlayerRepository(await SharedPreferences.getInstance()),
    questions: QuestionRepository(),
    audio: AudioService.silent(),
  );
}

Future<void> signUpAndLogIn(WidgetTester tester, String name) async {
  await tester.tap(find.text("Don't have an account? Sign up"));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('signup.userName')), name);
  await tester.enterText(find.byKey(const Key('signup.password')), 'secret');
  await tester.enterText(find.byKey(const Key('signup.confirm')), 'secret');
  await tester.tap(find.byKey(const Key('signup.submit')));
  await tester.pumpAndSettle();
  expect(find.text('Account created. Please log in.'), findsOneWidget);

  await tester.enterText(find.byKey(const Key('login.password')), 'secret');
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  expect(find.text('Welcome $name'), findsOneWidget);
}

/// Answers every question with the first option (or "x" for open ones).
Future<void> answerAll(WidgetTester tester) async {
  while (true) {
    final open = find.byKey(const Key('quiz.open'));
    if (open.evaluate().isNotEmpty) {
      await tester.enterText(open, 'jerusalem');
    } else {
      await tester.tap(find.byKey(const Key('quiz.option.0')));
    }
    await tester.pump();
    await tester.tap(find.byKey(const Key('quiz.ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz.feedback')), findsOneWidget);
    final done = find.widgetWithText(FilledButton, 'Finish').evaluate().isNotEmpty;
    await tester.tap(find.byKey(const Key('quiz.ok')));
    await tester.pumpAndSettle();
    if (done) return;
  }
}

void main() {

  testWidgets('sign up, play a single player game, see high score', (tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = await makeState();
    // Asset loading is real I/O, which fake-async pumping never waits for.
    await tester.runAsync(state.questions.loadAll);
    await tester.pumpWidget(TriviaApp(state: state));
    await tester.pumpAndSettle();
    await signUpAndLogIn(tester, 'alice');

    await tester.tap(find.byKey(const Key('home.single')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup.start')));
    await tester.pumpAndSettle();

    // No answer selected -> warning, question stays.
    await tester.tap(find.byKey(const Key('quiz.ok')));
    await tester.pump();
    expect(find.text("You didn't choose an answer"), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await answerAll(tester);

    final score = state.players.bestScore(state.player!);
    expect(find.byKey(const Key('summary.score')), findsOneWidget);
    expect(find.text(score > 0 ? 'New high score!' : 'You can do better...'), findsOneWidget);

    await tester.tap(find.byKey(const Key('summary.newGame')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('setup.start')), findsOneWidget);
  });

  testWidgets('1 vs 1 on one device', (tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = await makeState();
    // Asset loading is real I/O, which fake-async pumping never waits for.
    await tester.runAsync(state.questions.loadAll);
    await tester.pumpWidget(TriviaApp(state: state));
    await tester.pumpAndSettle();
    await signUpAndLogIn(tester, 'alice');

    await tester.tap(find.byKey(const Key('home.versus')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('setup.player2')), 'bob');
    await tester.tap(find.byKey(const Key('setup.start')));
    await tester.pumpAndSettle();

    await answerAll(tester);
    expect(find.text("bob's turn"), findsOneWidget);
    await tester.tap(find.byKey(const Key('handoff.ready')));
    await tester.pumpAndSettle();
    await answerAll(tester);

    // Same questions and same answers -> same score.
    expect(find.text("It's a draw!"), findsOneWidget);
  });

  testWidgets('switching to Hebrew makes the app right-to-left', (tester) async {
    final state = await makeState();
    await tester.pumpWidget(TriviaApp(state: state));
    await tester.pumpAndSettle();

    state.setLocale(const Locale('he'));
    await tester.pumpAndSettle();
    expect(find.text('היכנס'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.byKey(const Key('login.submit'))));
    expect(dir, TextDirection.rtl);
  });
}
