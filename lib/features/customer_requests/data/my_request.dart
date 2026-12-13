import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';

/// Which of the two customer lists a request belongs to.
enum RequestKind { monthly, flexible }

/// One row of `GET /customers/monthly-requests` or `GET /customers/flexible-requests`.
/// One model for both lists: the flexible fields are null on a monthly row and the other
/// way round. [status] is already the effective status (the server reads a pending
/// request past its 24 hours as `expired`). Names can be null.
class MyRequest {
  const MyRequest({
    required this.kind,
    required this.requestId,
    required this.messId,
    this.messName,
    required this.foodTypeId,
    this.foodTypeName,
    required this.serviceOfferedId,
    this.serviceOfferedName,
    required this.serviceTypeId,
    this.serviceTypeName,
    required this.packageTypeId,
    this.packageTypeName,
    required this.status,
    required this.requestedAt,
    required this.expiresAt,
    required this.cancelUntilAt,
    this.respondedAt,
    this.rejectionReason,
    required this.canCancel,
    this.monthlyCoins,
    this.noOfDaysRequested,
    this.noOfCoinsRequested,
    this.meals = const MealList(),
  });

  final RequestKind kind;
  final String requestId;
  final String messId;
  final String? messName;
  final int foodTypeId;
  final String? foodTypeName;
  final int serviceOfferedId;
  final String? serviceOfferedName;
  final int serviceTypeId;
  final String? serviceTypeName;
  final int packageTypeId;
  final String? packageTypeName;

  /// `pending`, `approved`, `rejected`, `expired` or `cancelled`.
  final String status;
  final DateTime requestedAt;
  final DateTime expiresAt;
  final DateTime cancelUntilAt;
  final DateTime? respondedAt;
  final String? rejectionReason;
  final bool canCancel;

  // Terms (not shown on the cards in this phase).
  final int? monthlyCoins;
  final int? noOfDaysRequested;
  final int? noOfCoinsRequested;

  /// The meals of the request (`meal_ids`, `meal_names`, `is_combo`); a combo has 2 or more.
  final MealList meals;

  /// "Lunch + Dinner" for a combo, else the single meal name.
  String? get mealLabel => meals.label ?? foodTypeName;

  bool get isPending => status == 'pending';

  factory MyRequest.fromJson(RequestKind kind, Map<String, dynamic> json) {
    DateTime time(String key) => DateTime.parse(json[key] as String);
    DateTime? optionalTime(String key) {
      final raw = json[key];
      return raw is String ? DateTime.parse(raw) : null;
    }

    return MyRequest(
      kind: kind,
      requestId: json['request_id'] as String,
      messId: json['mess_id'] as String,
      messName: json['mess_name'] as String?,
      foodTypeId: json['food_type_id'] as int,
      foodTypeName: json['food_type_name'] as String?,
      serviceOfferedId: json['service_offered_id'] as int,
      serviceOfferedName: json['service_offered_name'] as String?,
      serviceTypeId: json['service_type_id'] as int,
      serviceTypeName: json['service_type_name'] as String?,
      packageTypeId: json['package_type_id'] as int,
      packageTypeName: json['package_type_name'] as String?,
      status: json['status'] as String,
      requestedAt: time('requested_at'),
      expiresAt: time('expires_at'),
      cancelUntilAt: time('cancel_until_at'),
      respondedAt: optionalTime('responded_at'),
      rejectionReason: json['rejection_reason'] as String?,
      canCancel: json['can_cancel'] as bool? ?? false,
      monthlyCoins: json['monthly_coins'] as int?,
      noOfDaysRequested: json['no_of_days_requested'] as int?,
      noOfCoinsRequested: json['no_of_coins_requested'] as int?,
      meals: MealList.fromJson(json),
    );
  }
}
