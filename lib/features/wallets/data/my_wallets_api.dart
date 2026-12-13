import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/wallets/data/my_wallet.dart';

/// The customer's own wallets and the scan history of one wallet.
class MyWalletsApiService {
  const MyWalletsApiService();

  static const pageSize = 20;

  static String _base(RequestKind kind) => kind == RequestKind.monthly
      ? '/customers/monthly-wallets'
      : '/customers/flexible-wallets';

  List<dynamic> _list(http.Response response, String fallback) {
    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List) return decoded;
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }
    throw ApiException.fromResponse(response, fallback: fallback);
  }

  /// `GET /customers/monthly-wallets` or `/flexible-wallets`: a plain array, live wallets
  /// first. [status] null = no filter (`active`, `expired`, `carried_forward`...).
  Future<List<MyWallet>> fetch(
    RequestKind kind, {
    String? status,
    int limit = pageSize,
    int offset = 0,
  }) async {
    final query = <String, String>{
      if (status != null) 'status': status,
      'limit': '$limit',
      'offset': '$offset',
    };
    final response = await ApiClient.instance.get(
      '${_base(kind)}?${Uri(queryParameters: query).query}',
    );
    final rows = _list(
      response,
      'Could not load your wallets. Please try again.',
    );
    try {
      return rows
          .map((e) => MyWallet.fromJson(kind, e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw ApiException.fromResponse(
        response,
        fallback: 'Could not load your wallets. Please try again.',
      );
    }
  }

  /// `GET /customers/{monthly|flexible}-wallets/{id}/scans`: newest first.
  Future<List<WalletScan>> fetchScans(
    RequestKind kind,
    String walletId, {
    int limit = pageSize,
    int offset = 0,
  }) async {
    final query = Uri(
      queryParameters: {'limit': '$limit', 'offset': '$offset'},
    ).query;
    final response = await ApiClient.instance.get(
      '${_base(kind)}/$walletId/scans?$query',
    );
    final rows = _list(
      response,
      'Could not load the scan history. Please try again.',
    );
    try {
      return rows
          .map((e) => WalletScan.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw ApiException.fromResponse(
        response,
        fallback: 'Could not load the scan history. Please try again.',
      );
    }
  }
}
