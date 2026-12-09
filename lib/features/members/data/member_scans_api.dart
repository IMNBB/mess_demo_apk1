import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';

/// One scan of a member: `GET /accept_monthly_members/monthly_members/{member_id}/scans`
/// and `GET /accept_flexible_members/flexible_members/{member_id}/scans`.
class MemberScan {
  const MemberScan({
    required this.scanLogId,
    required this.scannedAt,
    required this.scanDate,
    required this.mealName,
    required this.coinsDeducted,
    required this.balanceAfter,
  });

  final int? scanLogId;

  /// The scan instant (the server sends UTC with a `Z`); shown in India time.
  final DateTime? scannedAt;

  /// The IST day of the scan, `YYYY-MM-DD`.
  final String? scanDate;
  final String? mealName;
  final int coinsDeducted;
  final int balanceAfter;

  factory MemberScan.fromJson(Map<String, dynamic> json) {
    String? text(Object? value) =>
        value is String && value.trim().isNotEmpty ? value : null;
    final at = json['scanned_at'];
    return MemberScan(
      scanLogId: (json['scan_log_id'] as num?)?.toInt(),
      scannedAt: at is String ? DateTime.tryParse(at) : null,
      scanDate: text(json['scan_date']),
      mealName: text(json['meal_name']),
      coinsDeducted: (json['coins_deducted'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt() ?? 0,
    );
  }
}

/// The scan history of one member, newest first. [date] is an optional IST day
/// `YYYY-MM-DD`.
class MemberScansApi {
  const MemberScansApi();

  Future<List<MemberScan>> getScans({
    required bool isMonthly,
    required int memberId,
    required int limit,
    required int offset,
    String? date,
  }) async {
    final base = isMonthly
        ? '/accept_monthly_members/monthly_members'
        : '/accept_flexible_members/flexible_members';
    final dateQuery = date == null ? '' : '&date=$date';
    final response = await ApiClient.instance.get(
      '$base/$memberId/scans?limit=$limit&offset=$offset$dateQuery',
    );
    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(MemberScan.fromJson)
              .toList();
        }
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }
    throw ApiException.fromResponse(
      response,
      fallback: 'Could not load the scans. Please try again later.',
    );
  }
}
