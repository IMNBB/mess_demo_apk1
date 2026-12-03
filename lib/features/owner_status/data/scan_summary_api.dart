import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';

/// One meal row of `GET /messes/me/scan-summary`.
class ScanSummaryMeal {
  const ScanSummaryMeal({
    required this.foodTypeId,
    required this.mealName,
    required this.scans,
    required this.membersActive,
  });

  final int foodTypeId;
  final String mealName;

  /// Successful scans of the day.
  final int scans;

  /// Members of this meal whose status is active and whose wallet is not finished,
  /// counted now.
  final int membersActive;

  factory ScanSummaryMeal.fromJson(Map<String, dynamic> json) {
    return ScanSummaryMeal(
      foodTypeId: (json['food_type_id'] as num).toInt(),
      mealName: json['meal_name'] as String? ?? '',
      scans: (json['scans'] as num?)?.toInt() ?? 0,
      membersActive: (json['members_active'] as num?)?.toInt() ?? 0,
    );
  }
}

/// `GET /messes/me/scan-summary`: `{date, meals: [...], total: {scans, members_active}}`.
/// The total `membersActive` counts different people, so it can be lower than the sum of
/// the meal rows.
class ScanSummary {
  const ScanSummary({
    required this.date,
    required this.meals,
    required this.totalScans,
    required this.totalMembersActive,
  });

  final String date;
  final List<ScanSummaryMeal> meals;
  final int totalScans;
  final int totalMembersActive;

  factory ScanSummary.fromJson(Map<String, dynamic> json) {
    final meals = json['meals'];
    final total = json['total'];
    final totalMap = total is Map<String, dynamic>
        ? total
        : const <String, dynamic>{};
    return ScanSummary(
      date: json['date'] as String? ?? '',
      meals: meals is List
          ? meals
                .whereType<Map<String, dynamic>>()
                .map(ScanSummaryMeal.fromJson)
                .toList()
          : const <ScanSummaryMeal>[],
      totalScans: (totalMap['scans'] as num?)?.toInt() ?? 0,
      totalMembersActive: (totalMap['members_active'] as num?)?.toInt() ?? 0,
    );
  }
}

class ScanSummaryApi {
  const ScanSummaryApi();

  /// Today's summary (the server's default date is today in IST). Verified owner only:
  /// 400 `Mess not verified` while the mess is pending.
  Future<ScanSummary> getTodaySummary() async {
    final response = await ApiClient.instance.get('/messes/me/scan-summary');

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
      fallback: "Could not load today's meals. Please try again later.",
    );
  }
}
