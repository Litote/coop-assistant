import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/shifts/member_shifts.dart';
import 'package:dio/dio.dart';

/// Version of the API contract this app speaks (see `docs/api.md`).
const int kSupportedApiVersion = 1;

/// A failed API call. [code] is the server's error code, or one of the
/// client-side codes below.
class CoopApiException implements Exception {
  const CoopApiException(this.code, [this.message = '']);

  /// The server could not be reached.
  static const String network = 'NETWORK';

  /// The address does not host a compatible coop-assistant module.
  static const String notACoopServer = 'NOT_A_COOP_SERVER';
  static const String unauthorized = 'UNAUTHORIZED';
  static const String consentRequired = 'CONSENT_REQUIRED';

  final String code;
  final String message;

  @override
  String toString() => 'CoopApiException($code, $message)';
}

/// What a correct password gives: a device token, or a code to enter first.
sealed class LoginOutcome {
  const LoginOutcome();
}

class LoginToken extends LoginOutcome {
  const LoginToken(this.token);

  final String token;
}

/// A code was sent by email to [email] (masked, `a•••@example.org`); it is
/// entered with [challenge] (feature `email_code`).
class LoginCodeSent extends LoginOutcome {
  const LoginCodeSent({required this.challenge, required this.email});

  final String challenge;
  final String email;
}

/// One page of the member's purchase lines.
class PurchasePage {
  const PurchasePage({required this.lines, required this.hasMore, this.nextCursor});

  final List<PurchaseLine> lines;
  final String? nextCursor;
  final bool hasMore;
}

/// One page of catalogue changes: [products] to store, [removedIds] to drop.
class ProductPage {
  const ProductPage({required this.products, required this.removedIds, required this.hasMore, this.nextCursor});

  final List<Product> products;
  final List<int> removedIds;
  final String? nextCursor;
  final bool hasMore;
}

/// Client of the `coop_shopping_api` Odoo module.
class CoopApi {
  CoopApi(this._dio);

  final Dio _dio;

  /// Reads the discovery document of the instance at [address] (scheme
  /// optional, `https` by default).
  Future<CoopServer> discover(String address) async {
    final baseUrl = normalizeServerAddress(address);
    final Object? body;
    try {
      body = (await _dio.get<Object?>('$baseUrl/.well-known/coop-app.json')).data;
    } on DioException catch (e) {
      throw e.response == null
          ? const CoopApiException(CoopApiException.network)
          : const CoopApiException(CoopApiException.notACoopServer);
    }
    if (body is! Map<String, dynamic> ||
        body['api_version'] != kSupportedApiVersion ||
        body['api_base'] is! String ||
        body['name'] is! String) {
      throw const CoopApiException(CoopApiException.notACoopServer);
    }
    final features = body['features'];
    return CoopServer(
      name: body['name'] as String,
      baseUrl: baseUrl,
      apiBase: body['api_base'] as String,
      features: features is List ? features.whereType<String>().toList() : const [],
    );
  }

  Future<LoginOutcome> login(
    CoopServer server, {
    required String login,
    required String password,
    required String deviceName,
  }) async {
    final body = await _call(
      () => _dio.post<Object?>(
        '${server.apiUrl}/login',
        data: {'login': login, 'password': password, 'device_name': deviceName},
      ),
    );
    if (body['code_required'] == true) {
      return LoginCodeSent(challenge: body['challenge'] as String, email: body['email'] as String? ?? '');
    }
    return LoginToken(body['token'] as String);
  }

  /// Exchanges the emailed [code] of [challenge] for a device token.
  Future<String> verifyLoginCode(CoopServer server, {required String challenge, required String code}) async {
    final body = await _call(
      () => _dio.post<Object?>('${server.apiUrl}/login/verify', data: {'challenge': challenge, 'code': code}),
    );
    return body['token'] as String;
  }

  Future<void> logout(Session session) =>
      _call(() => _dio.post<Object?>('${session.server.apiUrl}/logout', options: _auth(session)));

  Future<Member> me(Session session) async =>
      _member(await _call(() => _dio.get<Object?>('${session.server.apiUrl}/me', options: _auth(session))));

  Future<Member> setPurchaseHistoryConsent(Session session, {required bool enabled}) async => _member(
    await _call(
      () => _dio.post<Object?>(
        '${session.server.apiUrl}/me/consent',
        data: {'purchase_history': enabled},
        options: _auth(session),
      ),
    ),
  );

  Future<PurchasePage> purchases(Session session, {String? cursor}) async {
    final body = await _call(
      () => _dio.get<Object?>(
        '${session.server.apiUrl}/purchases',
        queryParameters: {'cursor': ?cursor},
        options: _auth(session),
      ),
    );
    return PurchasePage(
      lines: [for (final line in body['lines'] as List<dynamic>) _line(line as Map<String, dynamic>)],
      nextCursor: body['next_cursor'] as String?,
      hasMore: body['has_more'] as bool,
    );
  }

  /// Feature `ranking`: the household's rank, month by month.
  Future<Ranking> ranking(Session session) async {
    final body = await _call(
      () => _dio.get<Object?>('${session.server.apiUrl}/purchases/ranking', options: _auth(session)),
    );
    final lastYear = body['last_year'] as Map<String, dynamic>?;
    return Ranking(
      months: [
        for (final month in (body['months'] as List<dynamic>).cast<Map<String, dynamic>>())
          MonthRank(
            month: DateTime.parse('${month['month']}-01'),
            households: month['households'] as int,
            amountRank: month['amount_rank'] as int,
            ordersRank: month['orders_rank'] as int,
          ),
      ],
      lastYear: lastYear == null
          ? null
          : PeriodRank(
              households: lastYear['households'] as int,
              amountRank: lastYear['amount_rank'] as int,
              ordersRank: lastYear['orders_rank'] as int,
            ),
    );
  }

  /// Feature `shifts`: the member's upcoming shifts, points and status.
  Future<MemberShifts> shifts(Session session) async {
    final body = await _call(() => _dio.get<Object?>('${session.server.apiUrl}/me/shifts', options: _auth(session)));
    final points = body['points'] as Map<String, dynamic>?;
    final statusUntil = body['status_until'] as String?;
    final updatedAt = body['updated_at'] as String?;
    return MemberShifts(
      shifts: [
        for (final shift in (body['shifts'] as List<dynamic>).cast<Map<String, dynamic>>())
          Shift(
            id: shift['id'] as int,
            name: shift['name'] as String,
            start: _utc(shift['start'] as String),
            end: _utc(shift['end'] as String),
            exchangePending: shift['exchange_pending'] as bool,
          ),
      ],
      teamPoints: (points?['team'] as num?)?.toDouble(),
      advancePoints: (points?['advance'] as num?)?.toDouble(),
      status: ShiftStatus.ofCode(body['status'] as String?),
      statusUntil: statusUntil == null ? null : DateTime.parse(statusUntil),
      updatedAt: updatedAt == null ? null : _utc(updatedAt),
    );
  }

  Future<ProductPage> products(Session session, {String? cursor}) async {
    final body = await _call(
      () => _dio.get<Object?>(
        '${session.server.apiUrl}/products',
        queryParameters: {'cursor': ?cursor},
        options: _auth(session),
      ),
    );
    final items = (body['products'] as List<dynamic>).cast<Map<String, dynamic>>();
    return ProductPage(
      products: [
        for (final json in items)
          if (json['active'] as bool)
            Product(
              id: json['id'] as int,
              name: json['name'] as String,
              barcode: json['barcode'] as String?,
              category: json['category'] as String? ?? '',
              uom: json['uom'] as String,
              priceIncl: (json['price_incl'] as num).toDouble(),
              // Absent on a module older than the pictures.
              hasImage: json['has_image'] as bool? ?? false,
              // Absent on a module older than the labels.
              labels: ProductLabel.parse(json['labels'] as List<dynamic>? ?? const []),
              weight: (json['weight'] as num?)?.toDouble(),
              volume: (json['volume'] as num?)?.toDouble(),
              // Absent on a module older than these three.
              created: _day(json['created']),
              lastSale: _day(json['last_sale']),
              stock: (json['stock'] as num?)?.toDouble(),
            ),
      ],
      removedIds: [
        for (final json in items)
          if (!(json['active'] as bool)) json['id'] as int,
      ],
      nextCursor: body['next_cursor'] as String?,
      hasMore: body['has_more'] as bool,
    );
  }

  static DateTime? _day(Object? day) => day is String ? DateTime.parse(day) : null;

  /// Address of a product's picture; fetch it with [authHeaders].
  String productImageUrl(Session session, int productId) => '${session.server.apiUrl}/products/$productId/image';

  Map<String, String> authHeaders(Session session) => {'Authorization': 'Bearer ${session.token}'};

  Options _auth(Session session) => Options(headers: authHeaders(session));

  Future<Map<String, dynamic>> _call(Future<Response<Object?>> Function() request) async {
    try {
      final body = (await request()).data;
      return body is Map<String, dynamic> ? body : const {};
    } on DioException catch (e) {
      final body = e.response?.data;
      final error = body is Map<String, dynamic> ? body['error'] : null;
      if (error is Map<String, dynamic> && error['code'] is String) {
        throw CoopApiException(error['code'] as String, '${error['message'] ?? ''}');
      }
      throw CoopApiException(e.response == null ? CoopApiException.network : 'HTTP_${e.response!.statusCode}');
    }
  }

  Member _member(Map<String, dynamic> body) => Member(
    name: body['name'] as String,
    memberNumber: body['member_number'] as String?,
    purchaseHistoryConsent: body['purchase_history_consent'] as bool,
  );

  /// Odoo serves UTC date-times without a zone marker.
  DateTime _utc(String dateTime) => DateTime.parse('${dateTime.replaceFirst(' ', 'T')}Z');

  PurchaseLine _line(Map<String, dynamic> json) => PurchaseLine(
    id: json['id'] as int,
    orderId: json['order_id'] as int,
    date: _utc(json['date'] as String),
    productId: json['product_id'] as int,
    productName: json['product_name'] as String,
    barcode: json['barcode'] as String?,
    uom: json['uom'] as String,
    qty: (json['qty'] as num).toDouble(),
    totalIncl: (json['total_incl'] as num).toDouble(),
    // Added after the first API release: absent from older servers.
    orderRef: json['order_ref'] as String?,
    buyer: json['buyer'] as String?,
    category: json['category'] as String?,
    labels: switch (json['labels']) {
      final List<dynamic> codes => ProductLabel.parse(codes),
      _ => null,
    },
  );
}

/// Origin of the instance the member typed: `https` unless a scheme is given,
/// no path, no trailing slash.
String normalizeServerAddress(String address) {
  final trimmed = address.trim();
  final uri = Uri.tryParse(trimmed.contains('://') ? trimmed : 'https://$trimmed');
  if (uri == null || uri.host.isEmpty || (uri.scheme != 'https' && uri.scheme != 'http')) {
    throw const CoopApiException(CoopApiException.notACoopServer);
  }
  return uri.origin;
}
