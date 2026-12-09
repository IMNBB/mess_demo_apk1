import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/owner_status/data/scan_summary_api.dart';

/// One successful scan of `GET /messes/me/scans`. Any text may be missing.
class OwnerScan {
  const OwnerScan({
    required this.scannedAt,
    required this.coinsDeducted,
    required this.balanceAfter,
    this.memberName,
    this.mealName,
  });

  /// The scan time as an instant (the server sends UTC with a `Z`).
  final DateTime? scannedAt;
  final String? memberName;
  final String? mealName;
  final int coinsDeducted;
  final int balanceAfter;

  factory OwnerScan.fromJson(Map<String, dynamic> json) {
    return OwnerScan(
      scannedAt: _time(json['scanned_at']),
      memberName: _text(json['member_name']),
      mealName: _text(json['meal_name']),
      coinsDeducted: (json['coins_deducted'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt() ?? 0,
    );
  }
}

/// One refused scan attempt of `GET /messes/me/failed-scans`.
class OwnerFailedScan {
  const OwnerFailedScan({
    required this.attemptedAt,
    this.memberName,
    this.reasonText,
    this.mealName,
  });

  final DateTime? attemptedAt;
  final String? memberName;

  /// The readable reason (`reason_text`); the machine `reason` is not shown.
  final String? reasonText;
  final String? mealName;

  factory OwnerFailedScan.fromJson(Map<String, dynamic> json) {
    return OwnerFailedScan(
      attemptedAt: _time(json['attempted_at']),
      memberName: _text(json['member_name']),
      reasonText: _text(json['reason_text']),
      mealName: _text(json['meal_name']),
    );
  }
}

DateTime? _time(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

/// The owner's coin transaction calls. [date] is an IST day `YYYY-MM-DD`.
class OwnerTransactionsApi {
  const OwnerTransactionsApi();

  Future<List<OwnerScan>> getScans({
    required String date,
    required int limit,
    required int offset,
  }) async {
    final rows = await _getList(
      '/messes/me/scans',
      date,
      limit,
      offset,
      'Could not load the scans. Please try again later.',
    );
    return rows.map(OwnerScan.fromJson).toList();
  }

  Future<List<OwnerFailedScan>> getFailedScans({
    required String date,
    required int limit,
    required int offset,
  }) async {
    final rows = await _getList(
      '/messes/me/failed-scans',
      date,
      limit,
      offset,
      'Could not load the failed scans. Please try again later.',
    );
    return rows.map(OwnerFailedScan.fromJson).toList();
  }

  /// `GET /messes/me/scan-summary?date=`: scans per meal and in total for that day.
  Future<ScanSummary> getSummary(String date) async {
    final response = await ApiClient.instance.get(
      '/messes/me/scan-summary?date=$date',
    );
    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          return ScanSummary.fromJson(decoded);
        }
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }
    throw ApiException.fromResponse(
      response,
      fallback: 'Could not load the summary. Please try again later.',
    );
  }

  Future<List<Map<String, dynamic>>> _getList(
    String path,
    String date,
    int limit,
    int offset,
    String fallback,
  ) async {
    final response = await ApiClient.instance.get(
      '$path?date=$date&limit=$limit&offset=$offset',
    );
    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List) {
          return decoded.whereType<Map<String, dynamic>>().toList();
        }
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }
    throw ApiException.fromResponse(response, fallback: fallback);
  }
}
