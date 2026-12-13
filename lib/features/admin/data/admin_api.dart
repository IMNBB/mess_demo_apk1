import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_activity.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_dashboard.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_mess.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_user.dart';

/// Page size used by every admin list (the backend allows 1 to 100).
const int adminPageSize = 50;

/// Adds the non-empty query values to [path].
String _withQuery(String path, Map<String, Object?> query) {
  final params = <String, String>{
    for (final entry in query.entries)
      if (entry.value != null && '${entry.value}'.isNotEmpty)
        entry.key: '${entry.value}',
  };
  return params.isEmpty ? path : '$path?${Uri(queryParameters: params).query}';
}

dynamic _decode(List<int> bytes) => jsonDecode(utf8.decode(bytes));

/// GET that returns the decoded JSON of a 200 answer, or throws [ApiException].
Future<dynamic> _getJson(
  String path, {
  Map<String, Object?> query = const {},
  required String fallback,
}) async {
  final response = await ApiClient.instance.get(_withQuery(path, query));
  if (response.statusCode == 200) {
    return _decode(response.bodyBytes);
  }
  throw ApiException.fromResponse(response, fallback: fallback);
}

/// PATCH that returns the decoded JSON of a 200 answer, or throws [ApiException].
Future<Map<String, dynamic>> _patchJson(
  String path, {
  Object? body,
  required String fallback,
}) async {
  final response = await ApiClient.instance.patch(path, body: body);
  if (response.statusCode == 200) {
    return asMap(_decode(response.bodyBytes));
  }
  throw ApiException.fromResponse(response, fallback: fallback);
}

List<T> _rows<T>(dynamic decoded, T Function(Map<String, dynamic>) parse) => [
  for (final item in asList(decoded))
    if (item is Map<String, dynamic>) parse(item),
];

/// `GET /admin/dashboard`.
class AdminDashboardApi {
  const AdminDashboardApi();

  Future<AdminDashboard> fetch() async {
    final decoded = await _getJson(
      '/admin/dashboard',
      fallback: 'Could not load the dashboard. Please try again.',
    );
    return AdminDashboard.fromJson(asMap(decoded));
  }
}

/// Mess review: `/verify/messes`, `/verify/messes/{id}`, verify and reject.
class AdminMessApi {
  const AdminMessApi();

  /// [status] is `pending`, `verified` or `rejected`; null lists every mess.
  Future<List<AdminMess>> list({
    String? status,
    int limit = adminPageSize,
    int offset = 0,
  }) async {
    final decoded = await _getJson(
      '/verify/messes',
      query: {
        'verification_status': status,
        'limit': limit,
        'offset': offset,
      },
      fallback: 'Could not load the messes. Please try again.',
    );
    return _rows(decoded, AdminMess.fromJson);
  }

  Future<AdminMess> detail(String messId) async {
    final decoded = await _getJson(
      '/verify/messes/$messId',
      fallback: 'Could not load this mess. Please try again.',
    );
    return AdminMess.fromJson(asMap(decoded));
  }

  /// Returns the server's confirmation message.
  Future<String> verify(String messId) async {
    final json = await _patchJson(
      '/verify/mess/$messId/verify',
      fallback: 'Could not verify this mess. Please try again.',
    );
    return asString(json['message'], 'Mess verified.');
  }

  /// [reason] must be 3 to 500 characters (the server checks it too).
  Future<String> reject(String messId, String reason) async {
    final json = await _patchJson(
      '/verify/mess/$messId/reject',
      body: {'reason': reason},
      fallback: 'Could not reject this mess. Please try again.',
    );
    return asString(json['message'], 'Mess rejected.');
  }
}

/// `/admin/users` and `/admin/users/{id}`.
class AdminUserApi {
  const AdminUserApi();

  Future<List<AdminUser>> list({
    String? search,
    String? role,
    int limit = adminPageSize,
    int offset = 0,
  }) async {
    final decoded = await _getJson(
      '/admin/users',
      query: {
        'search': search?.trim(),
        'role': role,
        'limit': limit,
        'offset': offset,
      },
      fallback: 'Could not load the users. Please try again.',
    );
    return _rows(decoded, AdminUser.fromJson);
  }

  Future<AdminUserDetail> detail(String userId) async {
    final decoded = await _getJson(
      '/admin/users/$userId',
      fallback: 'Could not load this user. Please try again.',
    );
    return AdminUserDetail.fromJson(asMap(decoded));
  }

  /// Blocks a mess owner's account (the owner cannot sign in).
  Future<AdminAccountAction> block(String userId) => _act(userId, 'block');

  Future<AdminAccountAction> unblock(String userId) => _act(userId, 'unblock');

  Future<AdminAccountAction> _act(String userId, String action) async {
    final json = await _patchJson(
      '/admin/users/$userId/$action',
      fallback: 'Could not $action this account. Please try again.',
    );
    return AdminAccountAction.fromJson(json);
  }
}

/// `/admin/package-requests/{monthly|flexible}`.
class AdminRequestApi {
  const AdminRequestApi();

  Future<List<AdminPackageRequest>> list({
    required bool monthly,
    String? status,
    String? userId,
    String? messId,
    int limit = adminPageSize,
    int offset = 0,
  }) async {
    final decoded = await _getJson(
      '/admin/package-requests/${monthly ? 'monthly' : 'flexible'}',
      query: {
        'status': status,
        'user_id': userId,
        'mess_id': messId,
        'limit': limit,
        'offset': offset,
      },
      fallback: 'Could not load the requests. Please try again.',
    );
    return _rows(decoded, AdminPackageRequest.fromJson);
  }
}

/// `/admin/wallets/{monthly|flexible}`.
class AdminWalletApi {
  const AdminWalletApi();

  Future<List<AdminWallet>> list({
    required bool monthly,
    String? status,
    String? userId,
    String? messId,
    int limit = adminPageSize,
    int offset = 0,
  }) async {
    final decoded = await _getJson(
      '/admin/wallets/${monthly ? 'monthly' : 'flexible'}',
      query: {
        'status': status,
        'user_id': userId,
        'mess_id': messId,
        'limit': limit,
        'offset': offset,
      },
      fallback: 'Could not load the wallets. Please try again.',
    );
    return _rows(decoded, AdminWallet.fromJson);
  }
}

/// `/admin/transactions`.
class AdminTransactionApi {
  const AdminTransactionApi();

  Future<List<AdminTransaction>> list({
    String? userId,
    String? messId,
    int? foodTypeId,
    DateTime? dateFrom,
    DateTime? dateTo,
    int limit = adminPageSize,
    int offset = 0,
  }) async {
    final decoded = await _getJson(
      '/admin/transactions',
      query: {
        'user_id': userId,
        'mess_id': messId,
        'food_type_id': foodTypeId,
        'date_from': dateFrom == null ? null : isoDate(dateFrom),
        'date_to': dateTo == null ? null : isoDate(dateTo),
        'limit': limit,
        'offset': offset,
      },
      fallback: 'Could not load the transactions. Please try again.',
    );
    return _rows(decoded, AdminTransaction.fromJson);
  }
}

/// `PATCH /admin/members/{monthly|flexible}/{member_id}/{block|unblock}`.
class AdminMemberApi {
  const AdminMemberApi();

  Future<AdminMemberAction> block({
    required bool monthly,
    required String memberId,
  }) => _act(monthly: monthly, memberId: memberId, action: 'block');

  Future<AdminMemberAction> unblock({
    required bool monthly,
    required String memberId,
  }) => _act(monthly: monthly, memberId: memberId, action: 'unblock');

  Future<AdminMemberAction> _act({
    required bool monthly,
    required String memberId,
    required String action,
  }) async {
    final json = await _patchJson(
      '/admin/members/${monthly ? 'monthly' : 'flexible'}/$memberId/$action',
      fallback: 'Could not $action this member. Please try again.',
    );
    return AdminMemberAction.fromJson(json);
  }
}
