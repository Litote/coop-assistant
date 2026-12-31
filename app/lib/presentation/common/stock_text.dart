import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:material_ui/material_ui.dart';

/// The estimated stock of a product. Odoo's count may be negative: the stock is then
/// unavailable, and a tooltip (hover, or long press) gives the count.
class StockText extends StatelessWidget {
  const StockText(this.stock, {required this.uom, this.style, super.key});

  final double stock;
  final String uom;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = Text(stockLabel(stock, uom), style: style);
    return isNegativeStock(stock) ? Tooltip(message: negativeStockLabel(stock, uom), child: text) : text;
  }
}
