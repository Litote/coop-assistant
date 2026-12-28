/// A shift the member is expected at.
class Shift {
  const Shift({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
    this.exchangePending = false,
  });

  final int id;

  /// As the cooperative names it, e.g. "CLun-14h15".
  final String name;
  final DateTime start;
  final DateTime end;

  /// Offered for exchange and not taken yet: the member is still expected.
  final bool exchangePending;
}

/// Where the member stands with their shifts.
enum ShiftStatus {
  upToDate('up_to_date'),
  alert('alert'),
  delay('delay'),
  suspended('suspended'),
  unsubscribed('unsubscribed'),

  /// Something the members' office has to sort out.
  contactOffice('contact_office'),
  noShiftDue('no_shift_due');

  const ShiftStatus(this.code);

  /// The API's value.
  final String code;

  /// `null` for an unknown status: a server newer than the app may have others.
  static ShiftStatus? ofCode(String? code) {
    for (final status in values) {
      if (status.code == code) {
        return status;
      }
    }
    return null;
  }
}

/// The member's shifts, status and points, as of the server's last copy.
class MemberShifts {
  const MemberShifts({
    required this.shifts,
    this.advancePoints,
    this.teamPoints,
    this.status,
    this.statusUntil,
    this.updatedAt,
  });

  /// Soonest first.
  final List<Shift> shifts;

  /// Points of the extra (or flying team) shifts; `null` for who has no team at all.
  final double? advancePoints;

  /// The regular team's counter, 0 when up to date; `null` in the flying team or without a team.
  final double? teamPoints;
  final ShiftStatus? status;

  /// The day an alert or a delay ends in a suspension.
  final DateTime? statusUntil;

  /// The last change the server's copy knows of.
  final DateTime? updatedAt;

  /// The shifts not over at [now]: the app may stay open past the last answer.
  List<Shift> upcoming(DateTime now) => [
    for (final shift in shifts)
      if (shift.end.isAfter(now)) shift,
  ];
}

/// Calendar days from [now] to [instant], in the device's time: 0 for today.
int daysUntil(DateTime instant, DateTime now) {
  final day = instant.toLocal();
  final today = now.toLocal();
  // In UTC, so that a day is always 24 hours, whatever the clock changes.
  return DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
}
