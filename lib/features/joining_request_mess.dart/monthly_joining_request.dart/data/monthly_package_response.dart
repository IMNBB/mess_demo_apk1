import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';

/// Answer of the monthly and the flexible create/cancel endpoints (same shape):
/// `request_id`, the four single ids, `status`, `requested_at`, `expires_at`,
/// `cancel_until_at` and `rejection_reason`. Datetimes are UTC with a trailing `Z`.
class PackageRequestResponse {
  const PackageRequestResponse({
    required this.requestId,
    required this.foodTypeId,
    required this.serviceOfferedId,
    required this.serviceTypeId,
    required this.packageTypeId,
    required this.status,
    required this.requestedAt,
    required this.expiresAt,
    this.rejectionReason,
    this.cancelUntilAt,
    this.meals = const MealList(),
  });

  final String requestId;
  final int foodTypeId;
  final int serviceOfferedId;
  final int serviceTypeId;
  final int packageTypeId;
  final String status;
  final DateTime requestedAt;
  final DateTime expiresAt;
  final String? rejectionReason;
  final DateTime? cancelUntilAt;

  /// The meals of the request (`meal_ids`, `meal_names`, `is_combo`).
  final MealList meals;

  factory PackageRequestResponse.fromJson(Map<String, dynamic> j) =>
      PackageRequestResponse(
        requestId: j['request_id'] as String,
        foodTypeId: j['food_type_id'] as int,
        serviceOfferedId: j['service_offered_id'] as int,
        serviceTypeId: j['service_type_id'] as int,
        packageTypeId: j['package_type_id'] as int,
        status: j['status'] as String,
        requestedAt: DateTime.parse(j['requested_at'] as String),
        expiresAt: DateTime.parse(j['expires_at'] as String),
        rejectionReason: j['rejection_reason'] as String?,
        cancelUntilAt: j['cancel_until_at'] == null
            ? null
            : DateTime.parse(j['cancel_until_at'] as String),
        meals: MealList.fromJson(j),
      );
}
