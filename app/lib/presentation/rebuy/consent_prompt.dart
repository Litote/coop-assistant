import 'package:coop_assistant/presentation/rebuy/rebuy_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Asks the member to enable their purchase history, which the "buy again"
/// suggestions and the past orders are made from.
class PurchaseHistoryConsentPrompt extends StatelessWidget {
  const PurchaseHistoryConsentPrompt({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      // Not a lazy list: the button must exist even when the text pushes it below the fold.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Utiliser votre historique d'achats ?", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            const Text(
              "Pour vous suggérer les produits à racheter et afficher vos anciennes commandes, l'application a "
              'besoin de lire vos tickets de caisse des 24 derniers mois, enregistrés par votre coopérative.\n\n'
              'Ces données restent sur cet appareil. Selon votre coopérative, elles peuvent aussi être visibles '
              'des personnes de votre foyer qui ont activé leur historique. Vous pouvez désactiver cet accès à '
              'tout moment.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<RebuyCubit>().enablePurchaseHistory(),
              child: const Text("Activer l'historique d'achats"),
            ),
          ],
        ),
      ),
    ),
  );
}
