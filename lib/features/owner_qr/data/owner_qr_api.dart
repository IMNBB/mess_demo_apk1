import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/owner_qr/data/owner_qr.dart';

/// The owner's QR calls: read the active QR, create, renew, revoke and the history.
class OwnerQrApiService {
  const OwnerQrApiService();

  static const pageSize = 20;

  Map<String, dynamic> _map(http.Response response, String fallback) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }
    throw ApiException.fromResponse(response, fallback: fallback);
  }

  OwnerQr _qr(http.Response response, String fallback) {
    final json = _map(response, fallback);
    try {
      return OwnerQr.fromJson(json);
    } catch (_) {
      throw ApiException.fromResponse(response, fallback: fallback);
    }
  }

  /// `GET /qr/my-mess` (read only, never creates): the active QR with its picture, or
  /// null when the mess has none (404 `No active QR code`).
  Future<OwnerQr?> current() async {
    final response = await ApiClient.instance.get('/qr/my-mess');
    if (response.statusCode == 404) {
      final error = ApiException.fromResponse(response, fallback: '');
      if (error.message.toLowerCase().contains('no active qr')) return null;
      throw error;
    }
    return _qr(response, 'Could not load your QR. Please try again.');
  }

  /// `POST /qr/my-mess`: makes the first QR (or returns the active one).
  Future<OwnerQr> create() async {
    final response = await ApiClient.instance.post('/qr/my-mess');
    return _qr(response, 'Could not load your QR. Please try again.');
  }

  /// `POST /qr/my-mess/renew`: the old QR stops working, a new one is made.
  Future<OwnerQr> renew() async {
    final response = await ApiClient.instance.post(
      '/qr/my-mess/renew',
      body: <String, dynamic>{},
    );
    return _qr(response, 'Could not make a new QR. Please try again.');
  }

  /// `PATCH /qr/my-mess/revoke` (no id: the server finds the active QR from the token)
  /// with an optional reason (up to 500 characters).
  Future<void> revoke({String? reason}) async {
    final text = reason?.trim();
    final response = await ApiClient.instance.patch(
      '/qr/my-mess/revoke',
      body: <String, dynamic>{
        if (text != null && text.isNotEmpty) 'reason': text,
      },
    );
    _map(response, 'Could not revoke the QR. Please try again.');
  }

  /// `GET /qr/my-mess/history`: newest first.
  Future<List<OwnerQrHistoryItem>> history({
    int limit = pageSize,
    int offset = 0,
  }) async {
    final query = Uri(
      queryParameters: {'limit': '$limit', 'offset': '$offset'},
    ).query;
    final response = await ApiClient.instance.get('/qr/my-mess/history?$query');
    const fallback = 'Could not load the QR history. Please try again.';
    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List) {
          return decoded
              .map(
                (e) => OwnerQrHistoryItem.fromJson(e as Map<String, dynamic>),
              )
              .toList();
        }
      } catch (_) {
        // Falls through to the ApiException below.
      }
    }
    throw ApiException.fromResponse(response, fallback: fallback);
  }
}
