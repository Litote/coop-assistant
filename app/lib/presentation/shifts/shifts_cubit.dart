import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/domain/shifts/member_shifts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ShiftsState {
  const ShiftsState({this.shifts, this.busy = true, this.errorCode});

  /// The last answer, kept while refreshing and after a failure.
  final MemberShifts? shifts;
  final bool busy;
  final String? errorCode;
}

/// The member's shifts, read from the server (feature `shifts`).
class ShiftsCubit extends Cubit<ShiftsState> {
  ShiftsCubit({
    required Session session,
    required CoopApi api,
    required Future<void> Function() onUnauthorized,
    this.now = DateTime.now,
  }) : _session = session,
       _api = api,
       _onUnauthorized = onUnauthorized,
       super(const ShiftsState());

  final Session _session;
  final CoopApi _api;
  final Future<void> Function() _onUnauthorized;
  final DateTime Function() now;

  Future<void> refresh() async {
    emit(ShiftsState(shifts: state.shifts));
    try {
      final shifts = await _api.shifts(_session);
      if (!isClosed) {
        emit(ShiftsState(shifts: shifts, busy: false));
      }
    } on CoopApiException catch (e) {
      if (e.code == CoopApiException.unauthorized) {
        await _onUnauthorized();
      } else if (!isClosed) {
        emit(ShiftsState(shifts: state.shifts, busy: false, errorCode: e.code));
      }
    } on Object {
      // An answer that is not the contract's, such as a proxy's page.
      if (!isClosed) {
        emit(ShiftsState(shifts: state.shifts, busy: false, errorCode: 'INVALID_RESPONSE'));
      }
    }
  }
}
