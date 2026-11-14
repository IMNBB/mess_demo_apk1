import 'package:mess_demo_apk1/features/joining_request_mess.dart/RequestUserResponse.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/request_reference_response.dart';

class FlexibleRequestOwnerResponse {
  const FlexibleRequestOwnerResponse({
    required this.requestId,
    required this.userId,
    required this.messId,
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
    required this.requestValidTill,
    this.rejectionReason,
    this.canCancelTill,
  });

  final int requestId;
  final int userId;
  final int messId;

  final RequestUserResponse? user;

  final List<int> foodTypeId;
  final List<int> serviceTypeId;
  final List<int> serviceOfferedId;
  final List<int> packageTypeId;

  final List<MonthlyRequestFoodTypeResponse> foodTypes;
  final List<MonthlyRequestServiceTypeResponse> serviceTypes;
  final List<MonthlyRequestServiceOfferedResponse> servicesOffered;
  final PackageTypeResponse? packageType;

  final int noOfDaysRequested;
  final int noOfCoinsRequested;

  final String status;
  final DateTime requestedAt;
  final DateTime requestValidTill;

  final String? rejectionReason;
  final DateTime? canCancelTill;

  factory FlexibleRequestOwnerResponse.fromJson(Map<String, dynamic> json) {
    return FlexibleRequestOwnerResponse(
      requestId: json['request_id'] as int,
      userId: json['user_id'] as int,
      messId: json['mess_id'] as int,

      user: json['user'] == null
          ? null
          : RequestUserResponse.fromJson(json['user'] as Map<String, dynamic>),

      foodTypeId: List<int>.from(json['food_type_id'] as List<dynamic>? ?? []),

      serviceTypeId: List<int>.from(
        json['service_type_id'] as List<dynamic>? ?? [],
      ),

      serviceOfferedId: List<int>.from(
        json['service_offered_id'] as List<dynamic>? ?? [],
      ),

      packageTypeId: List<int>.from(
        json['package_type_id'] as List<dynamic>? ?? [],
      ),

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

      requestValidTill: DateTime.parse(json['request_valid_till'] as String),

      rejectionReason: json['rejection_reason'] as String?,

      canCancelTill: json['can_cancel_till'] == null
          ? null
          : DateTime.parse(json['can_cancel_till'] as String),
    );
  }
}
