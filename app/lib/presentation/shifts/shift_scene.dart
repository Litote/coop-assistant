import 'dart:math' as math;

import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:material_ui/material_ui.dart';

/// The app's basket in the hills, under the sun or, in the dark theme, the
/// moon: its vegetables pop up when the screen opens. Decorative: the texts
/// next to it say everything.
class ShiftScene extends StatelessWidget {
  const ShiftScene({required this.day, super.key});

  /// The day on the calendar leaf; `null` without a shift.
  final DateTime? day;

  @override
  Widget build(BuildContext context) {
    final night = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox(
        height: 168,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 1100),
          builder: (context, progress, leaf) => CustomPaint(
            painter: _ScenePainter(progress: progress, night: night),
            child: leaf,
          ),
          child: switch (day) {
            final day? => Align(
              alignment: const Alignment(-0.72, 0.1),
              child: Transform.rotate(angle: -0.07, child: CalendarLeaf(day: day, size: 84)),
            ),
            null => null,
          },
        ),
      ),
    );
  }
}

/// A tear-off calendar leaf: the month over the day. Decorative too.
class CalendarLeaf extends StatelessWidget {
  const CalendarLeaf({required this.day, required this.size, super.key});

  final DateTime day;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // The size is fixed, so the texts are too.
    child: MediaQuery.withNoTextScaling(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF5),
          borderRadius: BorderRadius.circular(size * 0.16),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: size * 0.32,
              color: const Color(0xFFC62828),
              alignment: Alignment.center,
              child: Text(
                shortMonthLabel(day),
                style: TextStyle(color: Colors.white, fontSize: size * 0.19, height: 1, fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${day.toLocal().day}',
                  style: TextStyle(
                    color: const Color(0xFF263238),
                    fontSize: size * 0.46,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({required this.progress, required this.night});

  /// From 0, an empty basket, to 1, a full one.
  final double progress;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    _paintLandscape(canvas, size);
    // The basket keeps the coordinates of icon/icon.svg, 124 wide and down to y = 166.
    const scale = 0.8;
    canvas
      ..translate(size.width * 0.72 - 100 * scale, size.height - 14 - 166 * scale)
      ..scale(scale);
    _paintBasket(canvas);
    canvas.restore();
  }

  void _paintLandscape(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final sky = night ? const [Color(0xFF12233F), Color(0xFF2F4A6B)] : const [Color(0xFF9BD7F0), Color(0xFFFFF3D1)];
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
        ).createShader(Offset.zero & size),
    );
    // The sun, or the moon, rises with the vegetables.
    final star = Offset(w * 0.45, h * (0.62 - 0.36 * Curves.easeOutCubic.transform(progress)));
    if (night) {
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: star, radius: 15)),
          Path()..addOval(Rect.fromCircle(center: star.translate(8, -5), radius: 13)),
        ),
        _fill(0xFFFFF3C4),
      );
      for (final (x, y) in const [(0.08, 0.14), (0.3, 0.1), (0.56, 0.12), (0.93, 0.2), (0.88, 0.48)]) {
        canvas.drawCircle(Offset(w * x, h * y), 1.4, _fill(0xCCFFFFFF));
      }
    } else {
      canvas
        ..drawCircle(star, 24, _fill(0x55FFD54F))
        ..drawCircle(star, 16, _fill(0xFFFFCA28));
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, h * 0.72)
          ..quadraticBezierTo(w * 0.25, h * 0.42, w * 0.55, h * 0.72)
          ..quadraticBezierTo(w * 0.8, h * 0.45, w, h * 0.62)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        _fill(night ? 0xFF2C5B3A : 0xFFA5D6A7),
      )
      ..drawPath(
        Path()
          ..moveTo(0, h * 0.86)
          ..quadraticBezierTo(w * 0.5, h * 0.66, w, h * 0.84)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        _fill(night ? 0xFF1B4327 : 0xFF66BB6A),
      );
  }

  void _paintBasket(Canvas canvas) {
    canvas.drawOval(const Rect.fromLTWH(46, 158, 108, 14), _fill(0x33000000));
    // From left to right, one after the other, behind the rim that hides their base.
    _pop(canvas, 0, const Offset(60, 100), -0.3, _paintLeek);
    _pop(canvas, 1, const Offset(86, 100), -0.08, _paintCarrot);
    _pop(canvas, 2, const Offset(116, 100), 0.1, _paintBaguette);
    _pop(canvas, 3, const Offset(140, 98), 0.2, _paintTomato);

    // The logo.
    canvas
      ..drawPath(
        Path()
          ..moveTo(66, 92)
          ..cubicTo(66, 52, 134, 52, 134, 92),
        _stroke(night ? 0xFFA5D6A7 : 0xFF388E3C, 8),
      )
      ..drawPath(
        Path()
          ..moveTo(100, 62)
          ..cubicTo(82, 54, 80, 32, 104, 20)
          ..cubicTo(120, 36, 118, 54, 100, 62)
          ..close(),
        _fill(0xFFC5E1A5),
      )
      ..drawPath(
        Path()
          ..moveTo(101, 58)
          ..cubicTo(102, 46, 104, 36, 104, 26),
        _stroke(0xFF2E7D32, 3),
      )
      ..drawPath(
        Path()
          ..moveTo(46, 100)
          ..lineTo(154, 100)
          ..lineTo(142, 156)
          ..quadraticBezierTo(140, 166, 130, 166)
          ..lineTo(70, 166)
          ..quadraticBezierTo(60, 166, 58, 156)
          ..close(),
        _fill(0xFFF4EBD0),
      );
    for (final (x, bottom) in const [(80.0, 156.0), (100.0, 158.0), (120.0, 156.0)]) {
      canvas.drawLine(Offset(x, 110), Offset(x, bottom), _stroke(0xFFD9C9A0, 5));
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(38, 88, 124, 16), const Radius.circular(8)),
      _fill(0xFFFFF8E1),
    );
  }

  /// Paints the vegetable of [rank] growing out of [base], which is its origin.
  void _pop(Canvas canvas, int rank, Offset base, double angle, void Function(Canvas) paintVegetable) {
    final start = 0.12 * rank;
    final grown = Curves.easeOutBack.transform(((progress - start) / 0.6).clamp(0.0, 1.0));
    canvas
      ..save()
      ..translate(base.dx, base.dy + 60 * (1 - grown))
      ..rotate(angle);
    if (progress > start) {
      paintVegetable(canvas);
    }
    canvas.restore();
  }

  void _paintLeek(Canvas canvas) {
    for (final (dx, color) in const [(-12.0, 0xFF388E3C), (12.0, 0xFF43A047), (0.0, 0xFF66BB6A)]) {
      canvas.drawPath(
        Path()
          ..moveTo(-5, -20)
          ..quadraticBezierTo(dx - 6, -42, dx, -58)
          ..quadraticBezierTo(dx + 6, -42, 5, -20)
          ..close(),
        _fill(color),
      );
    }
    canvas.drawRect(const Rect.fromLTRB(-5, -24, 5, 0), _fill(0xFFE8F5E9));
  }

  void _paintCarrot(Canvas canvas) {
    for (final angle in const [-0.45, 0.0, 0.45]) {
      canvas.drawLine(
        const Offset(0, -26),
        Offset(20 * math.sin(angle), -26 - 20 * math.cos(angle)),
        _stroke(0xFF43A047, 4),
      );
    }
    canvas
      ..drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTRB(-9, -30, 9, 0),
          topLeft: const Radius.circular(9),
          topRight: const Radius.circular(9),
        ),
        _fill(0xFFFB8C00),
      )
      ..drawLine(const Offset(-5, -18), const Offset(0, -18), _stroke(0xFFE65100, 2));
  }

  void _paintBaguette(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTRB(-8, -62, 8, 6), const Radius.circular(8)),
      _fill(0xFFD9944A),
    );
    for (final y in const [-50.0, -38.0, -26.0]) {
      canvas.drawLine(Offset(-4, y + 3), Offset(4, y - 3), _stroke(0xFFFBE0B5, 3));
    }
  }

  void _paintTomato(Canvas canvas) {
    canvas.drawCircle(const Offset(0, -15), 14, _fill(0xFFE53935));
    for (final angle in const [-1.1, 0.0, 1.1]) {
      canvas.drawLine(
        const Offset(0, -28),
        Offset(7 * math.sin(angle), -28 - 5 * math.cos(angle)),
        _stroke(0xFF2E7D32, 3),
      );
    }
  }

  Paint _fill(int color) => Paint()..color = Color(color);

  Paint _stroke(int color, double width) => Paint()
    ..color = Color(color)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.night != night;
}
