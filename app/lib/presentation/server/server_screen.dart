import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/domain/cooperatives/known_cooperatives.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/session/session_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The address offered at first launch: the one the build was [configured] with
/// (`--dart-define=DEFAULT_SERVER_ADDRESS=…`), if any; else, on the web, [origin],
/// as the app is usually served by its cooperative's server. In debug, the local Odoo.
@visibleForTesting
String suggestedServerAddress({
  required String configured,
  required bool debug,
  required bool web,
  required String origin,
}) {
  if (configured.isNotEmpty) return configured;
  if (debug) return 'http://localhost:8069';
  return web ? origin : '';
}

/// First launch: which cooperative does the member belong to? One of the
/// [cooperatives], or another one by its address.
class ServerScreen extends StatefulWidget {
  const ServerScreen({this.cooperatives = knownCooperatives, @visibleForTesting this.suggestedAddress, super.key});

  final List<KnownCooperative> cooperatives;

  /// Replaces the address suggested for this build.
  final String? suggestedAddress;

  @override
  State<ServerScreen> createState() => _ServerScreenState();
}

class _ServerScreenState extends State<ServerScreen> {
  late final _address = TextEditingController(
    text:
        widget.suggestedAddress ??
        suggestedServerAddress(
          configured: const String.fromEnvironment('DEFAULT_SERVER_ADDRESS'),
          debug: kDebugMode,
          web: kIsWeb,
          origin: kIsWeb ? Uri.base.origin : '',
        ),
  );

  /// Whether the address field is shown: on request, or when there is
  /// something to suggest that the list does not offer.
  late var _typing = widget.cooperatives.isEmpty || (_address.text.isNotEmpty && !_isListed(_address.text));
  var _busy = false;
  String? _listError;
  String? _addressError;

  bool _isListed(String address) {
    final host = Uri.tryParse(address)?.host;
    return widget.cooperatives.any((cooperative) => Uri.parse(cooperative.address).host == host);
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _submitAddress() async {
    if (_address.text.trim().isEmpty) {
      setState(() {
        _listError = null;
        _addressError = "Saisissez l'adresse du site de votre coopérative.";
      });
      return;
    }
    await _choose(_address.text, onError: (message) => _addressError = message);
  }

  Future<void> _choose(String address, {required void Function(String message) onError}) async {
    setState(() {
      _busy = true;
      _listError = null;
      _addressError = null;
    });
    try {
      await context.read<SessionCubit>().chooseServer(address);
    } on CoopApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          onError(errorMessage(e.code));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Votre coopérative')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.all(24),
          shrinkWrap: true,
          children: [
            if (widget.cooperatives.isNotEmpty) ...[
              const Text('Choisissez votre coopérative.'),
              const SizedBox(height: 16),
              for (final cooperative in widget.cooperatives)
                _CooperativeCard(
                  cooperative: cooperative,
                  onTap: _busy ? null : () => _choose(cooperative.address, onError: (message) => _listError = message),
                ),
              if (_listError case final error?) ...[
                const SizedBox(height: 12),
                Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 16),
            ],
            if (_typing)
              ..._addressForm()
            else
              TextButton(
                onPressed: _busy ? null : () => setState(() => _typing = true),
                child: const Text("Ma coopérative n'est pas dans la liste"),
              ),
          ],
        ),
      ),
    ),
  );

  List<Widget> _addressForm() => [
    Text(
      widget.cooperatives.isEmpty
          ? "Saisissez l'adresse du site de votre coopérative, celle où vous consultez votre espace membre."
          : "Votre coopérative n'est pas dans la liste ? Saisissez l'adresse de son site, "
                'celle où vous consultez votre espace membre.',
    ),
    const SizedBox(height: 16),
    TextField(
      controller: _address,
      keyboardType: TextInputType.url,
      autocorrect: false,
      decoration: InputDecoration(
        labelText: 'Adresse du site',
        hintText: 'membres.macoop.fr',
        errorText: _addressError,
        errorMaxLines: 3,
        border: const OutlineInputBorder(),
      ),
      onSubmitted: (_) => _submitAddress(),
    ),
    const SizedBox(height: 16),
    FilledButton(onPressed: _busy ? null : _submitAddress, child: const Text('Continuer')),
  ];
}

class _CooperativeCard extends StatelessWidget {
  const _CooperativeCard({required this.cooperative, required this.onTap});

  final KnownCooperative cooperative;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: _logo(context),
      title: Text(cooperative.name),
      subtitle: Text(Uri.parse(cooperative.address).host),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );

  Widget _logo(BuildContext context) {
    final logo = cooperative.logo;
    return Container(
      width: 72,
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        // Logos are drawn for a white page, whatever the theme.
        color: logo == null ? Theme.of(context).colorScheme.surfaceContainerHighest : Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: logo == null
          ? Icon(Icons.storefront_outlined, color: Theme.of(context).colorScheme.outline)
          : Image.asset(logo, fit: BoxFit.contain, excludeFromSemantics: true),
    );
  }
}
