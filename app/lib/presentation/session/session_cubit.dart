import 'dart:async';

import 'package:coop_assistant/data/auth/session_store.dart';
import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class SessionState {
  const SessionState();
}

class SessionLoading extends SessionState {
  const SessionLoading();
}

/// No cooperative chosen yet.
class SessionNoServer extends SessionState {
  const SessionNoServer();
}

class SessionLoggedOut extends SessionState {
  const SessionLoggedOut(this.server);

  final CoopServer server;
}

class SessionLoggedIn extends SessionState {
  const SessionLoggedIn(this.session, {this.serverUnreachable = false});

  final Session session;

  /// The cooperative's address has not answered for a while: it may have moved.
  final bool serverUnreachable;
}

/// Which cooperative the app talks to, and as whom. Failed calls throw
/// [CoopApiException] for the calling screen to show.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required CoopApi api,
    required SessionStore store,
    required Future<void> Function() clearLocalData,
    required Future<void> Function() clearServerData,
    required String deviceName,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _store = store,
       _clearLocalData = clearLocalData,
       _clearServerData = clearServerData,
       _deviceName = deviceName,
       _now = now,
       super(const SessionLoading());

  /// The address is deemed lost after this many failed checks in a row…
  static const unreachableFailures = 3;

  /// …spread over at least this long, so a phone offline for an afternoon
  /// does not ask its member to change address.
  static const unreachablePeriod = Duration(days: 1);

  final CoopApi _api;
  final SessionStore _store;

  /// Drops everything cached for the member and their cooperative.
  /// Drops everything cached for the member and their cooperative.
  final Future<void> Function() _clearLocalData;

  /// Drops what came from the cooperative's server, keeping the shopping list.
  final Future<void> Function() _clearServerData;
  final String _deviceName;
  final DateTime Function() _now;

  Future<void> restore() async {
    final server = await _store.readServer();
    final token = await _store.readToken();
    final unreachable = _isLasting(await _store.readUnreachable());
    emit(switch ((server, token)) {
      (null, _) => const SessionNoServer(),
      (final server?, null) => SessionLoggedOut(server),
      (final server?, final token?) => SessionLoggedIn(
        Session(server: server, token: token),
        serverUnreachable: unreachable,
      ),
    });
    if (server != null) {
      unawaited(checkServer());
    }
  }

  /// Reads the cooperative's description again, best effort: a server
  /// upgraded since it was chosen may offer new features, and an address
  /// that stopped answering may have moved.
  Future<void> checkServer() async {
    final server = switch (state) {
      SessionLoggedIn(:final session) => session.server,
      SessionLoggedOut(:final server) => server,
      _ => null,
    };
    if (server == null) {
      return;
    }
    final CoopServer fresh;
    try {
      fresh = await _api.discover(server.baseUrl);
    } on CoopApiException catch (e) {
      if (e.code == CoopApiException.network || e.code == CoopApiException.notACoopServer) {
        await _recordFailure(server);
      }
      return;
    }
    await _store.writeUnreachable(null);
    final changed =
        fresh.baseUrl == server.baseUrl && !(listEquals(fresh.features, server.features) && fresh.name == server.name);
    if (changed) {
      await _store.writeServer(fresh);
    }
    final current = state;
    switch (current) {
      case SessionLoggedIn(:final session, :final serverUnreachable)
          when session.server.baseUrl == server.baseUrl && (changed || serverUnreachable):
        emit(SessionLoggedIn(Session(server: changed ? fresh : session.server, token: session.token)));
      case SessionLoggedOut(server: final shown) when shown.baseUrl == server.baseUrl && changed:
        emit(SessionLoggedOut(fresh));
      default:
    }
  }

  Future<void> _recordFailure(CoopServer server) async {
    final previous = await _store.readUnreachable();
    final record = ServerUnreachable(since: previous?.since ?? _now(), failures: (previous?.failures ?? 0) + 1);
    await _store.writeUnreachable(record);
    final current = state;
    if (_isLasting(record) &&
        current is SessionLoggedIn &&
        !current.serverUnreachable &&
        current.session.server.baseUrl == server.baseUrl) {
      emit(SessionLoggedIn(current.session, serverUnreachable: true));
    }
  }

  bool _isLasting(ServerUnreachable? record) =>
      record != null && record.failures >= unreachableFailures && _now().difference(record.since) >= unreachablePeriod;

  Future<void> chooseServer(String address) async {
    final server = await _api.discover(address);
    await _store.writeServer(server);
    await _store.writeUnreachable(null);
    emit(SessionLoggedOut(server));
  }

  Future<void> forgetServer() async {
    await _store.writeServer(null);
    await _store.writeUnreachable(null);
    emit(const SessionNoServer());
  }

  /// The cooperative's address no longer answers: forgets it and the session
  /// opened there (the token cannot be revoked), so the member can type the
  /// new one. The shopping list is kept.
  Future<void> changeServer() async {
    if (state is! SessionLoggedIn) {
      return;
    }
    await _store.writeToken(null);
    await _clearServerData();
    await forgetServer();
  }

  Future<void> login({required String login, required String password}) async {
    final current = state;
    if (current is! SessionLoggedOut) {
      return;
    }
    final token = await _api.login(current.server, login: login, password: password, deviceName: _deviceName);
    await _store.writeToken(token);
    emit(SessionLoggedIn(Session(server: current.server, token: token)));
  }

  /// Revokes the device token (best effort when offline) and drops the
  /// member's cached data.
  Future<void> logout() async {
    final current = state;
    if (current is! SessionLoggedIn) {
      return;
    }
    try {
      await _api.logout(current.session);
    } on CoopApiException {
      // The token stays valid server-side until it expires; nothing local is kept.
    }
    await _signOutLocally(current.session.server);
  }

  /// The server refused the token (revoked or expired).
  Future<void> expire() async {
    final current = state;
    if (current is SessionLoggedIn) {
      await _signOutLocally(current.session.server);
    }
  }

  Future<void> _signOutLocally(CoopServer server) async {
    await _store.writeToken(null);
    await _clearLocalData();
    emit(SessionLoggedOut(server));
  }
}
