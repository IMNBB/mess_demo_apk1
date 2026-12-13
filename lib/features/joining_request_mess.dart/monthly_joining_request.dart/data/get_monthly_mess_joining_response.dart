import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/RequestUserResponse.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/request_reference_response.dart';

class MonthlyRequestOwnerResponse {
  const MonthlyRequestOwnerResponse({
    required this.requestId,
    required this.customer,
    required this.user,
    required this.foodTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
    required this.packageTypeId,
    required this.packageType,
    required this.monthlyCoins,
    required this.isCarryForward,
    required this.carryForwardPoints,
    required this.isExtendable,
    required this.extendedDays,
    required this.status,
    required this.requestedAt,
    required this.expiresAt,
    required this.foodTypes,
    required this.serviceTypes,
    required this.servicesOffered,
    this.rejectionReason,
    this.cancelUntilAt,
    this.respondedAt,
    this.validityDays,
    this.meals = const MealList(),
  });

  final String requestId;

  /// The code of the customer: the same in every row of one person (grouping only).
  final String customer;

  final RequestUserResponse? user;

  // One request = one food type, one service offered, one service type, one package type.
  final int foodTypeId;
  final int serviceTypeId;
  final int serviceOfferedId;
  final int packageTypeId;
  final PackageTypeResponse? packageType;

  // Snapshot of the monthly config the request was made under.
  final int monthlyCoins;
  final bool isCarryForward;
  final int carryForwardPoints;
  final bool isExtendable;
  final int extendedDays;

  final String status;
  final DateTime requestedAt;
  final DateTime expiresAt;

  final String? rejectionReason;
  final DateTime? cancelUntilAt;

  /// When the owner decided; null while pending. `status` can also be `expired` (a pending
  /// request past `expires_at`).
  final DateTime? respondedAt;

  final List<MonthlyRequestFoodTypeResponse> foodTypes;
  final List<MonthlyRequestServiceTypeResponse> serviceTypes;
  final List<MonthlyRequestServiceOfferedResponse> servicesOffered;

  /// Combo package: the snapshot of the package's days (null for a single-meal request)
  /// and the meals of the request (`meal_ids`, `meal_names`, `is_combo`).
  final int? validityDays;
  final MealList meals;

  factory MonthlyRequestOwnerResponse.fromJson(Map<String, dynamic> json) {
    return MonthlyRequestOwnerResponse(
      requestId: json['request_id'] as String,
      customer: json['customer'] as String,

      user: json['user'] == null
          ? null
          : RequestUserResponse.fromJson(json['user'] as Map<String, dynamic>),

      foodTypeId: json['food_type_id'] as int,
      serviceTypeId: json['service_type_id'] as int,
      serviceOfferedId: json['service_offered_id'] as int,
      packageTypeId: json['package_type_id'] as int,

      packageType: json['package_type'] == null
          ? null
          : PackageTypeResponse.fromJson(
              json['package_type'] as Map<String, dynamic>,
            ),

      monthlyCoins: json['monthly_coins'] as int,
      isCarryForward: json['is_carry_forward'] as bool,
      carryForwardPoints: json['carry_forward_points'] as int,
      isExtendable: json['is_extendable'] as bool,
      extendedDays: json['extended_days'] as int,

      status: json['status'] as String,

      validityDays: (json['validity_days'] as num?)?.toInt(),
      meals: MealList.fromJson(json),

      requestedAt: DateTime.parse(json['requested_at'] as String),

      expiresAt: DateTime.parse(json['expires_at'] as String),

      rejectionReason: json['rejection_reason'] as String?,

      cancelUntilAt: json['cancel_until_at'] == null
          ? null
          : DateTime.parse(json['cancel_until_at'] as String),

      respondedAt: json['responded_at'] == null
          ? null
          : DateTime.parse(json['responded_at'] as String),

      foodTypes: (json['food_types'] as List<dynamic>? ?? [])
          .map(
            (item) => MonthlyRequestFoodTypeResponse.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),

      serviceTypes: (json['service_types'] as List<dynamic>? ?? [])
          .map(
            (item) => MonthlyRequestServiceTypeResponse.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),

      servicesOffered: (json['services_offered'] as List<dynamic>? ?? [])
          .map(
            (item) => MonthlyRequestServiceOfferedResponse.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}
