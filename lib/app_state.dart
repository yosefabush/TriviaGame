import 'package:material_ui/material_ui.dart';

import 'data/player_repository.dart';
import 'data/question_repository.dart';
import 'models/player.dart';
import 'services/audio_service.dart';

/// App-wide state: the signed-in player, the language and the services.
///
/// Replaces the static fields the Swing version shared between windows
/// (`LogIn.currentPlayer`, `LocalizationUtil.localizedResourceBundle`, ...).
class AppState extends ChangeNotifier {
  AppState({
    required this.players,
    required this.questions,
    required this.audio,
    Locale locale = const Locale('en'),
  }) : _locale = locale; // ignore: prefer_initializing_formals

  final PlayerRepository players;
  final QuestionRepository questions;
  final AudioService audio;

  Locale _locale;
  Player? _player;

  Locale get locale => _locale;
  Player? get player => _player;
  bool get musicOn => audio.musicOn;

  void setLocale(Locale locale) {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
  }

  void signIn(Player player) {
    _player = player;
    notifyListeners();
  }

  void updatePlayer(Player player) {
    _player = player;
    notifyListeners();
  }

  Future<void> signOut() async {
    _player = null;
    await audio.setMusic(false);
    notifyListeners();
  }

  Future<void> toggleMusic() async {
    await audio.setMusic(!audio.musicOn);
    notifyListeners();
  }
}

/// Makes [AppState] available to the widget tree and rebuilds dependents
/// when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads the state without subscribing to changes (for callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
