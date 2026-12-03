import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/session/session_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Second step of the login: the code sent by email.
class CodeScreen extends StatefulWidget {
  const CodeScreen({required this.server, required this.email, super.key});

  final CoopServer server;

  /// Where the code was sent, masked.
  final String email;

  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  final _code = TextEditingController();
  var _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(SessionCubit session) action, {String? done}) async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await action(context.read<SessionCubit>());
      if (mounted) {
        setState(() {
          _busy = false;
          _info = done;
        });
      }
    } on CoopApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(e.code);
        });
      }
    }
  }

  Future<void> _submit() async {
    final code = _code.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'Saisissez les 6 chiffres du code reçu par mail.');
      return;
    }
    await _run((session) => session.verifyCode(code));
  }

  Future<void> _resend() async {
    _code.clear();
    await _run((session) => session.resendCode(), done: 'Un nouveau code a été envoyé.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.server.name),
      leading: BackButton(onPressed: _busy ? null : () => context.read<SessionCubit>().cancelCode()),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.all(24),
          shrinkWrap: true,
          children: [
            Text(
              widget.email.isEmpty
                  ? 'Un code de connexion vous a été envoyé par mail.'
                  : 'Un code de connexion vous a été envoyé à ${widget.email}.',
            ),
            const SizedBox(height: 4),
            const Text('Il est valable 10 minutes. Pensez à regarder dans les indésirables.'),
            const SizedBox(height: 16),
            TextField(
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              autofillHints: const [AutofillHints.oneTimeCode],
              decoration: const InputDecoration(labelText: 'Code à 6 chiffres', border: OutlineInputBorder()),
              onSubmitted: (_) => _submit(),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (_info case final info?) ...[const SizedBox(height: 12), Text(info)],
            const SizedBox(height: 16),
            FilledButton(onPressed: _busy ? null : _submit, child: const Text('Valider')),
            TextButton(onPressed: _busy ? null : _resend, child: const Text('Renvoyer un code')),
          ],
        ),
      ),
    ),
  );
}
