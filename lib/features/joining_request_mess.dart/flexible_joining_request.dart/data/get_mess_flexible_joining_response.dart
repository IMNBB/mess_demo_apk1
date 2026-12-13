import 'package:mess_demo_apk1/features/joining_request_mess.dart/RequestUserResponse.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/request_reference_response.dart';

class FlexibleRequestOwnerResponse {
  const FlexibleRequestOwnerResponse({
    required this.requestId,
    required this.customer,
    required this.user,
    required this.foodTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
    required this.packageTypeId,
    required this.foodTypes,
    required this.serviceTypes,
    required this.servicesOffered,
    required this.packageType,
    required this.noOfDaysRequested,
    required this.noOfCoinsRequested,
    required this.status,
    required this.requestedAt,
    required this.expiresAt,
    this.rejectionReason,
    this.cancelUntilAt,
    this.respondedAt,
  });

  final String requestId;

  /// The code of the customer: the same in every row of one person (grouping only).
  final String customer;

  final RequestUserResponse? user;

  final int foodTypeId;
  final int serviceTypeId;
  final int serviceOfferedId;
  final int packageTypeId;

  final List<MonthlyRequestFoodTypeResponse> foodTypes;
  final List<MonthlyRequestServiceTypeResponse> serviceTypes;
  final List<MonthlyRequestServiceOfferedResponse> servicesOffered;
  final PackageTypeResponse? packageType;

  final int noOfDaysRequested;
  final int noOfCoinsRequested;

  final String status;
  final DateTime requestedAt;
  final DateTime expiresAt;

  final String? rejectionReason;
  final DateTime? cancelUntilAt;

  /// When the owner decided; null while pending. `status` can also be `expired`.
  final DateTime? respondedAt;

  factory FlexibleRequestOwnerResponse.fromJson(Map<String, dynamic> json) {
    return FlexibleRequestOwnerResponse(
      requestId: json['request_id'] as String,
      customer: json['customer'] as String,

      user: json['user'] == null
          ? null
          : RequestUserResponse.fromJson(json['user'] as Map<String, dynamic>),

      foodTypeId: json['food_type_id'] as int,
      serviceTypeId: json['service_type_id'] as int,
      serviceOfferedId: json['service_offered_id'] as int,
      packageTypeId: json['package_type_id'] as int,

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

      packageType: json['package_type'] == null
          ? null
          : PackageTypeResponse.fromJson(
              json['package_type'] as Map<String, dynamic>,
            ),

      noOfDaysRequested: json['no_of_days_requested'] as int,
      noOfCoinsRequested: json['no_of_coins_requested'] as int,

      status: json['status'] as String,

      requestedAt: DateTime.parse(json['requested_at'] as String),

      expiresAt: DateTime.parse(json['expires_at'] as String),

      rejectionReason: json['rejection_reason'] as String?,

      cancelUntilAt: json['cancel_until_at'] == null
          ? null
          : DateTime.parse(json['cancel_until_at'] as String),

      respondedAt: json['responded_at'] == null
          ? null
          : DateTime.parse(json['responded_at'] as String),
    );
  }
}
