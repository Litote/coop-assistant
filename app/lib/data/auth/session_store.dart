import 'dart:convert';

import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Remembers the chosen cooperative and the device token across launches.
abstract interface class SessionStore {
  Future<CoopServer?> readServer();

  Future<void> writeServer(CoopServer? server);

  Future<String?> readToken();

  Future<void> writeToken(String? token);

  Future<ServerUnreachable?> readUnreachable();

  Future<void> writeUnreachable(ServerUnreachable? unreachable);
}

/// The cooperative's address has not answered since [since], [failures]
/// checks in a row.
class ServerUnreachable {
  const ServerUnreachable({required this.since, required this.failures});

  factory ServerUnreachable.fromJson(Map<String, dynamic> json) =>
      ServerUnreachable(since: DateTime.parse(json['since'] as String), failures: json['failures'] as int);

  final DateTime since;
  final int failures;

  Map<String, dynamic> toJson() => {'since': since.toUtc().toIso8601String(), 'failures': failures};
}

class SecureSessionStore implements SessionStore {
  const SecureSessionStore([this._storage = const FlutterSecureStorage()]);

  static const _serverKey = 'coop_server';
  static const _tokenKey = 'device_token';
  static const _unreachableKey = 'server_unreachable';

  final FlutterSecureStorage _storage;

  @override
  Future<CoopServer?> readServer() async {
    final json = await _storage.read(key: _serverKey);
    return json == null ? null : CoopServer.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  @override
  Future<void> writeServer(CoopServer? server) =>
      _storage.write(key: _serverKey, value: server == null ? null : jsonEncode(server.toJson()));

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> writeToken(String? token) => _storage.write(key: _tokenKey, value: token);

  @override
  Future<ServerUnreachable?> readUnreachable() async {
    final json = await _storage.read(key: _unreachableKey);
    return json == null ? null : ServerUnreachable.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  @override
  Future<void> writeUnreachable(ServerUnreachable? unreachable) =>
      _storage.write(key: _unreachableKey, value: unreachable == null ? null : jsonEncode(unreachable.toJson()));
}

class InMemorySessionStore implements SessionStore {
  InMemorySessionStore({this.server, this.token, this.unreachable});

  CoopServer? server;
  String? token;
  ServerUnreachable? unreachable;

  @override
  Future<CoopServer?> readServer() async => server;

  @override
  Future<void> writeServer(CoopServer? server) async => this.server = server;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String? token) async => this.token = token;

  @override
  Future<ServerUnreachable?> readUnreachable() async => unreachable;

  @override
  Future<void> writeUnreachable(ServerUnreachable? unreachable) async => this.unreachable = unreachable;
}
