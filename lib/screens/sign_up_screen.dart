import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/player_repository.dart';
import '../l10n/strings.dart';
import '../models/player.dart';
import '../widgets/common.dart';

/// Account form used both to sign up and to edit a profile.
///
/// Pops with the (new) user name on success.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.editing});

  /// When set, the form edits this player instead of creating a new one.
  final Player? editing;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late final _userName = TextEditingController(text: widget.editing?.userName);
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _userName.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final state = AppScope.read(context);
    final editing = widget.editing;
    setState(() => _busy = true);
    try {
      final Player player;
      if (editing == null) {
        player = await state.players.signUp(_userName.text, _password.text, _confirm.text);
      } else {
        player = await state.players
            .updateProfile(editing, _userName.text, _password.text, _confirm.text);
        state.updatePlayer(player);
      }
      if (mounted) Navigator.of(context).pop(player.userName);
    } on AccountException catch (e) {
      if (mounted) showMessage(context, S.of(context).accountError(e.error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final editing = widget.editing != null;
    return GameScaffold(
      title: editing ? s.editProfile : s.signUpTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('signup.userName'),
            controller: _userName,
            decoration: InputDecoration(labelText: s.userName),
            textInputAction: TextInputAction.next,
          ),
          gap,
          TextField(
            key: const Key('signup.password'),
            controller: _password,
            decoration: InputDecoration(labelText: s.password),
            obscureText: true,
            textInputAction: TextInputAction.next,
          ),
          gap,
          TextField(
            key: const Key('signup.confirm'),
            controller: _confirm,
            decoration: InputDecoration(labelText: s.confirmPassword),
            obscureText: true,
            onSubmitted: (_) => _busy ? null : _submit(),
          ),
          gap,
          FilledButton(
            key: const Key('signup.submit'),
            onPressed: _busy ? null : _submit,
            child: Text(editing ? s.save : s.signUp),
          ),
        ],
      ),
    );
  }
}
