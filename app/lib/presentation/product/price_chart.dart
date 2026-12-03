import 'dart:math' as math;

import 'package:coop_assistant/domain/prices/price_history.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:material_ui/material_ui.dart';

/// A product's unit price over time, as a step line: a price holds until the
/// next change. Under it, on the same time axis, the quantity the member bought
/// each month, as bars. Pointing at the chart reads the price at that date and
/// what was bought that month.
class PriceChart extends StatefulWidget {
  const PriceChart({
    required this.changes,
    required this.until,
    required this.uom,
    this.quantities = const [],
    this.since,
    super.key,
  }) : assert(changes.length > 0, 'a price chart needs at least one price');

  /// Left edge of the time axis; the first price or purchase when later, or
  /// when not given.
  final DateTime? since;

  /// Successive prices, oldest first.
  final List<PriceChange> changes;

  /// What was bought each month, oldest first; none: no bars.
  final List<MonthlyQuantity> quantities;

  /// Right edge of the time axis (today).
  final DateTime until;
  final String uom;

  @override
  State<PriceChart> createState() => _PriceChartState();
}

class _PriceChartState extends State<PriceChart> {
  /// Horizontal position pointed at, in the widget's coordinates.
  double? _pointer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final geometry = _Geometry(widget.changes, widget.quantities, widget.until, since: widget.since);
    final scheme = theme.colorScheme;
    return Semantics(
      label:
          'Évolution du prix : de ${unitPriceLabel(widget.changes.first.price, widget.uom)} '
          'le ${fullDayLabel(widget.changes.first.since)} à ${unitPriceLabel(widget.changes.last.price, widget.uom)} '
          "aujourd'hui."
          '${widget.quantities.isEmpty ? '' : ' Acheté ${widget.quantities.length} mois sur la période.'}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, geometry.height);
          final pointed = _pointer == null ? null : geometry.changeAt(_pointer!, size);
          final pointedMonth = _pointer == null ? null : geometry.monthAt(_pointer!, size);
          return MouseRegion(
            onHover: (event) => setState(() => _pointer = event.localPosition.dx),
            onExit: (_) => setState(() => _pointer = null),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => setState(() => _pointer = details.localPosition.dx),
              onHorizontalDragUpdate: (details) => setState(() => _pointer = details.localPosition.dx),
              child: SizedBox.fromSize(
                size: size,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _PriceChartPainter(
                          geometry: geometry,
                          pointer: _pointer,
                          line: scheme.primary,
                          bar: scheme.tertiary,
                          surface: scheme.surface,
                          grid: scheme.outlineVariant,
                          labelStyle: theme.textTheme.labelSmall!.copyWith(color: scheme.onSurfaceVariant),
                          uom: widget.uom,
                        ),
                      ),
                    ),
                    // The value read stays in text ink, above the plot.
                    Positioned(
                      left: _Geometry.left,
                      top: 0,
                      child: Text(
                        _pointer == null
                            ? 'Touchez la courbe pour lire un prix'
                            : [
                                if (pointed == null)
                                  'Pas de prix connu'
                                else
                                  '${unitPriceLabel(pointed.price, widget.uom)} depuis le ${fullDayLabel(pointed.since)}',
                                if (widget.quantities.isNotEmpty)
                                  boughtInMonthLabel(
                                    pointedMonth?.quantity ?? 0,
                                    widget.uom,
                                    geometry.monthOf(_pointer!, size),
                                  ),
                              ].join(' · '),
                        style: _pointer == null
                            ? theme.textTheme.labelSmall!.copyWith(color: theme.colorScheme.onSurfaceVariant)
                            : theme.textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Maps dates and prices to the plot area.
class _Geometry {
  _Geometry(this.changes, this.quantities, DateTime until, {DateTime? since})
    : start = [
        ?since,
        changes.first.since,
        if (quantities.isNotEmpty) quantities.first.month,
      ].reduce((a, b) => a.isBefore(b) ? a : b),
      // A history that starts today still gets a visible segment.
      end = until.isAfter(changes.first.since.add(const Duration(days: 1)))
          ? until
          : changes.first.since.add(const Duration(days: 1)) {
    final prices = changes.map((change) => change.price);
    final low = prices.reduce(math.min);
    final high = prices.reduce(math.max);
    final margin = high == low ? math.max(high * 0.05, 0.05) : (high - low) * 0.15;
    minPrice = low - margin;
    maxPrice = high + margin;
    maxQuantity = quantities.map((month) => month.quantity).fold(0, math.max);
  }

  static const double left = 8;
  static const double right = 8;
  static const double top = 28;
  static const double bottom = 22;

  /// Height of the band of monthly bars, under the price plot.
  static const double barsHeight = 72;

  /// Between the price plot and the bars: room for the bars' caption.
  static const double barsGap = 24;

  final List<PriceChange> changes;
  final List<MonthlyQuantity> quantities;
  late final double maxQuantity;

  bool get hasBars => quantities.isNotEmpty;

  double get height => hasBars ? 200 + barsGap + barsHeight : 200;

  /// Bottom of the price plot.
  double priceBaseline(Size size) => hasBars ? size.height - bottom - barsHeight - barsGap : size.height - bottom;

  /// Bottom of the bars, and of the whole plot.
  double baseline(Size size) => size.height - bottom;
  final DateTime start;
  final DateTime end;
  late final double minPrice;
  late final double maxPrice;

  double x(DateTime date, Size size) {
    final span = end.difference(start).inSeconds;
    final ratio = (date.difference(start).inSeconds / span).clamp(0.0, 1.0);
    return left + ratio * (size.width - left - right);
  }

  double y(double price, Size size) {
    final ratio = (price - minPrice) / (maxPrice - minPrice);
    final base = priceBaseline(size);
    return base - ratio * (base - top);
  }

  /// Top of the bar for [quantity].
  double barTop(double quantity, Size size) =>
      baseline(size) - (maxQuantity == 0 ? 0 : quantity / maxQuantity) * barsHeight;

  /// The price in force at horizontal position [dx]; `null` before the first one.
  PriceChange? changeAt(double dx, Size size) => changes.where((change) => x(change.since, size) <= dx).lastOrNull;

  /// The first of January of each year inside the axis.
  List<DateTime> get yearStarts => [
    for (var year = start.year + 1; DateTime(year).isBefore(end); year++) DateTime(year),
  ];

  /// The calendar month at horizontal position [dx].
  DateTime monthOf(double dx, Size size) {
    final ratio = ((dx - left) / (size.width - left - right)).clamp(0.0, 1.0);
    final date = start.add(Duration(seconds: (end.difference(start).inSeconds * ratio).round()));
    return DateTime(date.year, date.month);
  }

  /// What was bought in the month at [dx]; `null` when nothing was.
  MonthlyQuantity? monthAt(double dx, Size size) {
    final month = monthOf(dx, size);
    return quantities.where((bought) => bought.month == month).firstOrNull;
  }
}

class _PriceChartPainter extends CustomPainter {
  const _PriceChartPainter({
    required this.geometry,
    required this.pointer,
    required this.line,
    required this.bar,
    required this.surface,
    required this.grid,
    required this.labelStyle,
    required this.uom,
  });

  final _Geometry geometry;
  final double? pointer;
  final Color line;
  final Color bar;
  final Color surface;
  final Color grid;
  final TextStyle labelStyle;
  final String uom;

  @override
  void paint(Canvas canvas, Size size) {
    final changes = geometry.changes;
    final prices = changes.map((change) => change.price);
    final low = prices.reduce(math.min);
    final high = prices.reduce(math.max);
    const plotLeft = _Geometry.left;
    final plotRight = size.width - _Geometry.right;
    final baseline = geometry.priceBaseline(size);
    final axis = geometry.baseline(size);

    // Recessive reference lines at the lowest and highest price, labelled in place.
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final price in {low, high}) {
      final y = geometry.y(price, size);
      canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), gridPaint);
      final label = _text(unitPriceLabel(price, uom));
      // Above its line, except the lowest one when both exist.
      final above = price == high;
      label.paint(canvas, Offset(plotRight - label.width, above ? y - label.height - 2 : y + 2));
    }
    canvas.drawLine(Offset(plotLeft, baseline), Offset(plotRight, baseline), gridPaint);

    if (geometry.hasBars) {
      _paintBars(canvas, size, gridPaint, plotLeft, plotRight, axis);
    }

    // The step line: each price holds until the next change, the last one until today.
    final path = Path()..moveTo(geometry.x(changes.first.since, size), geometry.y(changes.first.price, size));
    for (var i = 1; i < changes.length; i++) {
      final x = geometry.x(changes[i].since, size);
      path
        ..lineTo(x, geometry.y(changes[i - 1].price, size))
        ..lineTo(x, geometry.y(changes[i].price, size));
    }
    path.lineTo(plotRight, geometry.y(changes.last.price, size));
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // One marker per change, ringed with the surface so overlaps stay legible.
    for (final change in changes) {
      final center = Offset(geometry.x(change.since, size), geometry.y(change.price, size));
      canvas
        ..drawCircle(center, 6, Paint()..color = surface)
        ..drawCircle(center, 4, Paint()..color = line);
    }

    if (pointer case final dx?) {
      final x = dx.clamp(plotLeft, plotRight);
      canvas.drawLine(Offset(x, _Geometry.top - 4), Offset(x, axis), gridPaint..strokeWidth = 1.5);
      if (geometry.changeAt(x, size) case final pointed?) {
        canvas
          ..drawCircle(Offset(x, geometry.y(pointed.price, size)), 7, Paint()..color = surface)
          ..drawCircle(Offset(x, geometry.y(pointed.price, size)), 5, Paint()..color = line);
      }
    }

    final startLabel = _text(fullDayLabel(geometry.start));
    final endLabel = _text("aujourd'hui");
    startLabel.paint(canvas, Offset(plotLeft, axis + 4));
    final endLeft = plotRight - endLabel.width;
    if (endLeft > plotLeft + startLabel.width + 12) {
      endLabel.paint(canvas, Offset(endLeft, axis + 4));
    }

    // Each new year: a faint tick through both plots, its year under the axis
    // where it does not run into the edge labels.
    final yearPaint = Paint()
      ..color = grid.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (final year in geometry.yearStarts) {
      final x = geometry.x(year, size);
      canvas.drawLine(Offset(x, _Geometry.top), Offset(x, axis), yearPaint);
      final label = _text('${year.year}');
      final left = x - label.width / 2;
      if (left > plotLeft + startLabel.width + 8 && left + label.width < endLeft - 8) {
        label.paint(canvas, Offset(left, axis + 4));
      }
    }
  }

  /// One bar per month bought, spanning most of that month on the time axis;
  /// the month pointed at in full colour.
  void _paintBars(Canvas canvas, Size size, Paint gridPaint, double plotLeft, double plotRight, double axis) {
    final pointedMonth = pointer == null ? null : geometry.monthOf(pointer!, size);
    final barsTop = axis - _Geometry.barsHeight;
    _text('Quantité achetée par mois').paint(canvas, Offset(plotLeft, barsTop - _Geometry.barsGap + 4));
    canvas
      ..drawLine(Offset(plotLeft, barsTop), Offset(plotRight, barsTop), gridPaint)
      ..drawLine(Offset(plotLeft, axis), Offset(plotRight, axis), gridPaint);
    final most = _text(quantityLabel(geometry.maxQuantity, uom));
    most.paint(canvas, Offset(plotRight - most.width, barsTop - most.height - 2));
    for (final bought in geometry.quantities) {
      final from = geometry.x(bought.month, size);
      final to = geometry.x(DateTime(bought.month.year, bought.month.month + 1), size);
      final width = math.max((to - from) * 0.7, 3);
      final center = (from + to) / 2;
      final pointed = bought.month == pointedMonth;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(center - width / 2, geometry.barTop(bought.quantity, size), center + width / 2, axis),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        ),
        Paint()..color = pointed || pointedMonth == null ? bar : bar.withValues(alpha: 0.45),
      );
    }
  }

  TextPainter _text(String text) => TextPainter(
    text: TextSpan(text: text, style: labelStyle),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(_PriceChartPainter oldDelegate) =>
      oldDelegate.geometry.changes != geometry.changes ||
      oldDelegate.geometry.quantities != geometry.quantities ||
      oldDelegate.pointer != pointer ||
      oldDelegate.line != line ||
      oldDelegate.surface != surface;
}
