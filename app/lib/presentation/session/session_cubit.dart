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

/// The password was right; the code sent to [email] (masked) is awaited.
class SessionAwaitingCode extends SessionState {
  const SessionAwaitingCode(this.server, {required this.email});

  final CoopServer server;
  final String email;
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
    this.homeAddress,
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

  /// The cooperative the app belongs to, if any: on the web, the app is served
  /// by its cooperative's server, so the member is not asked for its address.
  final String? homeAddress;

  final CoopApi _api;
  final SessionStore _store;

  /// Drops everything cached for the member and their cooperative.
  final Future<void> Function() _clearLocalData;

  /// Drops what came from the cooperative's server, keeping the shopping list.
  final Future<void> Function() _clearServerData;
  final String _deviceName;
  final DateTime Function() _now;

  /// The login waiting for its code. The password is kept in memory only, to
  /// send a new code, and dropped once the code is entered or the login left.
  ({String challenge, String login, String password})? _pending;

  Future<void> restore() async {
    final server = await _store.readServer() ?? await _discoverHome();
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

  /// The cooperative at [homeAddress], remembered as the chosen one; null if
  /// there is none or it does not answer, to let the member type an address.
  Future<CoopServer?> _discoverHome() async {
    final address = homeAddress;
    if (address == null) {
      return null;
    }
    try {
      final server = await _api.discover(address);
      await _store.writeServer(server);
      return server;
    } on CoopApiException {
      return null;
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
    _pending = null;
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
    await _requestLogin(current.server, login: login, password: password);
  }

  Future<void> _requestLogin(CoopServer server, {required String login, required String password}) async {
    switch (await _api.login(server, login: login, password: password, deviceName: _deviceName)) {
      case LoginToken(:final token):
        await _signIn(server, token);
      case LoginCodeSent(:final challenge, :final email):
        _pending = (challenge: challenge, login: login, password: password);
        emit(SessionAwaitingCode(server, email: email));
    }
  }

  /// Enters the code sent by email, which opens the session.
  Future<void> verifyCode(String code) async {
    final current = state;
    final pending = _pending;
    if (current is! SessionAwaitingCode || pending == null) {
      return;
    }
    final token = await _api.verifyLoginCode(current.server, challenge: pending.challenge, code: code);
    await _signIn(current.server, token);
  }

  /// Asks for a new code, with the login and password just entered.
  Future<void> resendCode() async {
    final current = state;
    final pending = _pending;
    if (current is! SessionAwaitingCode || pending == null) {
      return;
    }
    await _requestLogin(current.server, login: pending.login, password: pending.password);
  }

  /// Back to the login form, forgetting the password.
  void cancelCode() {
    final current = state;
    if (current is SessionAwaitingCode) {
      _pending = null;
      emit(SessionLoggedOut(current.server));
    }
  }

  Future<void> _signIn(CoopServer server, String token) async {
    _pending = null;
    await _store.writeToken(token);
    emit(SessionLoggedIn(Session(server: server, token: token)));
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
