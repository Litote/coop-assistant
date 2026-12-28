import 'package:coop_assistant/domain/shifts/member_shifts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a shift stays upcoming until it ends', () {
    final shift = Shift(id: 1, name: 'A', start: DateTime(2026, 12, 28, 14), end: DateTime(2026, 12, 28, 17));
    final shifts = MemberShifts(shifts: [shift], advancePoints: 0);

    expect(shifts.upcoming(DateTime(2026, 12, 28, 16, 59)), [shift]);
    expect(shifts.upcoming(DateTime(2026, 12, 28, 17)), isEmpty);
  });

  test('days are counted on the calendar, not in hours', () {
    expect(daysUntil(DateTime(2026, 12, 28, 23), DateTime(2026, 12, 28, 8)), 0);
    expect(daysUntil(DateTime(2026, 12, 29, 6), DateTime(2026, 12, 28, 23)), 1);
    // Over the change to summer time, a day of 23 hours in France.
    expect(daysUntil(DateTime(2027, 3, 29), DateTime(2027, 3, 27)), 2);
  });
}
