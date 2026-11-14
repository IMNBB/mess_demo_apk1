import 'package:mess_demo_apk1/features/joining_request_mess.dart/RequestUserResponse.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/request_reference_response.dart';

class MonthlyRequestOwnerResponse {
  const MonthlyRequestOwnerResponse({
    required this.requestId,
    required this.userId,
    required this.messId,
    required this.user,
    required this.packageTypeId,
    required this.packageType,
    required this.status,
    required this.requestedAt,
    required this.requestValidTill,
    required this.foodTypes,
    required this.serviceTypes,
    required this.servicesOffered,
    this.rejectionReason,
    this.canCancelTill,
  });

  final int requestId;
  final int userId;
  final int messId;

  final RequestUserResponse? user;

  final int packageTypeId;
  final PackageTypeResponse? packageType;

  final String status;
  final DateTime requestedAt;
  final DateTime requestValidTill;

  final String? rejectionReason;
  final DateTime? canCancelTill;

  final List<MonthlyRequestFoodTypeResponse> foodTypes;
  final List<MonthlyRequestServiceTypeResponse> serviceTypes;
  final List<MonthlyRequestServiceOfferedResponse> servicesOffered;

  factory MonthlyRequestOwnerResponse.fromJson(Map<String, dynamic> json) {
    return MonthlyRequestOwnerResponse(
      requestId: json['request_id'] as int,
      userId: json['user_id'] as int,
      messId: json['mess_id'] as int,

      user: json['user'] == null
          ? null
          : RequestUserResponse.fromJson(json['user'] as Map<String, dynamic>),

      packageTypeId: json['package_type_id'] as int,

      packageType: json['package_type'] == null
          ? null
          : PackageTypeResponse.fromJson(
              json['package_type'] as Map<String, dynamic>,
            ),

      status: json['status'] as String,

      requestedAt: DateTime.parse(json['requested_at'] as String),

      requestValidTill: DateTime.parse(json['request_valid_till'] as String),

      rejectionReason: json['rejection_reason'] as String?,

      canCancelTill: json['can_cancel_till'] == null
          ? null
          : DateTime.parse(json['can_cancel_till'] as String),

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
