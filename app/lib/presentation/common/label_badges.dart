import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:material_ui/material_ui.dart';

IconData labelIcon(ProductLabel label) => switch (label) {
  ProductLabel.organic => Icons.eco_outlined,
  ProductLabel.local => Icons.place_outlined,
};

/// The labels of a product, one small badge each.
class LabelBadges extends StatelessWidget {
  const LabelBadges(this.labels, {super.key});

  final Set<ProductLabel> labels;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 6, runSpacing: 4, children: [for (final label in labels) _badge(Theme.of(context), label)]);

  Widget _badge(ThemeData theme, ProductLabel label) {
    final (background, ink) = switch (label) {
      ProductLabel.organic => (theme.colorScheme.primaryContainer, theme.colorScheme.onPrimaryContainer),
      ProductLabel.local => (theme.colorScheme.tertiaryContainer, theme.colorScheme.onTertiaryContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(labelIcon(label), size: 14, color: ink),
          const SizedBox(width: 4),
          Text(labelName(label), style: theme.textTheme.labelSmall!.copyWith(color: ink)),
        ],
      ),
    );
  }
}
