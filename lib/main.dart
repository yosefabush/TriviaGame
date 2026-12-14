import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'app_state.dart';
import 'data/player_repository.dart';
import 'data/question_repository.dart';
import 'services/audio_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(
    players: await PlayerRepository.open(),
    questions: QuestionRepository(),
    audio: AudioService(),
  );
  runApp(TriviaApp(state: state));
}
