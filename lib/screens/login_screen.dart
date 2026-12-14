import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/player_repository.dart';
import '../l10n/strings.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userName = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _userName.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    final state = AppScope.read(context);
    setState(() => _busy = true);
    try {
      final player = await state.players.logIn(_userName.text, _password.text);
      state.signIn(player);
      await state.audio.setMusic(true);
      if (!mounted) return;
      _password.clear();
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on AccountException catch (e) {
      if (mounted) showMessage(context, S.of(context).accountError(e.error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signUp() async {
    final created = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );
    if (created != null && mounted) {
      _userName.text = created;
      showMessage(context, S.of(context).signUpSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return GameScaffold(
      title: s.appTitle,
      automaticallyImplyLeading: false,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.quiz, size: 96),
            gap,
            TextField(
              key: const Key('login.userName'),
              controller: _userName,
              decoration: InputDecoration(labelText: s.userName),
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
            ),
            gap,
            TextField(
              key: const Key('login.password'),
              controller: _password,
              decoration: InputDecoration(labelText: s.password),
              autofillHints: const [AutofillHints.password],
              obscureText: true,
              onSubmitted: (_) => _busy ? null : _logIn(),
            ),
            gap,
            FilledButton(
              key: const Key('login.submit'),
              onPressed: _busy ? null : _logIn,
              child: Text(s.logIn),
            ),
            TextButton(onPressed: _busy ? null : _signUp, child: Text(s.noAccount)),
          ],
        ),
      ),
    );
  }
}
