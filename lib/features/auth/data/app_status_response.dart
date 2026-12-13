import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';

/// One entry of `customer_context.active_memberships`.
class ActiveMembership {
  const ActiveMembership({
    required this.messId,
    required this.messName,
    required this.packageKind,
    this.memberId,
    this.requestId,
    this.foodTypeId,
    this.serviceOfferedId,
    this.serviceTypeId,
    required this.status,
    this.coinsLeft,
    this.startDate,
    this.endDate,
    this.daysLeft,
    this.activateBy,
    this.walletStatus,
    this.walletId,
    this.meals = const MealList(),
  });

  final String messId;
  final String messName;

  /// `monthly` or `flexible`.
  final String packageKind;
  final String? memberId;
  final String? requestId;
  final int? foodTypeId;
  final int? serviceOfferedId;
  final int? serviceTypeId;
  final String status;

  /// Wallet fields (all optional, null when the server does not send them).
  final int? coinsLeft;
  final DateTime? startDate;

  /// The last valid day.
  final DateTime? endDate;
  final int? daysLeft;

  /// Monthly wallet not started yet: the last day to scan and start it.
  final DateTime? activateBy;

  /// `active` or `frozen`.
  final String? walletStatus;

  /// The member's wallet id; null when the server sends none (the home card then opens
  /// the My wallets list instead of the detail).
  final String? walletId;

  /// The meals of the membership (`meal_ids`, `meal_names`, `is_combo`): one for a
  /// single-meal wallet, 2 or more for a combo (then `foodTypeId` is only its first meal).
  final MealList meals;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static int? _int(Object? value) => value is num ? value.toInt() : null;

  factory ActiveMembership.fromJson(Map<String, dynamic> json) {
    return ActiveMembership(
      messId: json['mess_id'] as String,
      messName: json['mess_name'] as String? ?? '',
      packageKind: json['package_kind'] as String? ?? 'monthly',
      memberId: json['member_id'] as String?,
      requestId: json['request_id'] as String?,
      foodTypeId: json['food_type_id'] as int?,
      serviceOfferedId: json['service_offered_id'] as int?,
      serviceTypeId: json['service_type_id'] as int?,
      status: json['status'] as String? ?? 'active',
      coinsLeft: _int(json['coins_left']),
      startDate: _date(json['start_date']),
      endDate: _date(json['end_date']),
      daysLeft: _int(json['days_left']),
      activateBy: _date(json['activate_by']),
      walletStatus: json['wallet_status'] as String?,
      walletId: json['wallet_id'] as String?,
      meals: MealList.fromJson(json),
    );
  }
}

/// Parsed `GET /auth/app-status` answer (only what the app needs to choose a screen).
class AppStatusResponse {
  const AppStatusResponse({
    required this.role,
    this.accountType,
    this.draftStep,
    this.hasOwnerDraft = false,
    this.hasMess = false,
    this.messVerificationStatus,
    this.rejectionReason,
    this.customerProfileCompleted = false,
    this.activeMembershipCount = 0,
    this.pendingRequestCount = 0,
    this.activeMemberships = const [],
  });

  final String role;

  /// `customer`, `owner` or `admin` as stored by the server; null when an older server
  /// does not send it (the router then falls back to guessing from the draft / mess).
  final String? accountType;
  final bool hasOwnerDraft;
  final String? draftStep;
  final bool hasMess;
  final String? messVerificationStatus;

  /// `owner_context.rejection_reason`: set only while the mess is rejected.
  final String? rejectionReason;
  final bool customerProfileCompleted;
  final int activeMembershipCount;
  final int pendingRequestCount;

  /// The entries behind [activeMembershipCount] (the customer home shows them as wallets).
  final List<ActiveMembership> activeMemberships;

  factory AppStatusResponse.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? const {};
    final draft = json['owner_draft_context'] as Map<String, dynamic>?;
    final owner = json['owner_context'] as Map<String, dynamic>?;
    final customer = json['customer_context'] as Map<String, dynamic>?;

    final memberships = <ActiveMembership>[
      for (final item
          in (customer?['active_memberships'] as List<dynamic>? ?? const []))
        if (item is Map<String, dynamic>) ActiveMembership.fromJson(item),
    ];

    return AppStatusResponse(
      role: user['role'] as String? ?? 'customer',
      accountType: user['account_type'] as String?,
      hasOwnerDraft: draft != null,
      draftStep: draft?['current_step'] as String?,
      hasMess: owner != null,
      messVerificationStatus: owner?['verification_status'] as String?,
      rejectionReason: owner?['rejection_reason'] as String?,
      customerProfileCompleted:
          customer?['profile_completed'] as bool? ?? false,
      activeMembershipCount:
          (customer?['active_memberships'] as List<dynamic>?)?.length ?? 0,
      activeMemberships: memberships,
      pendingRequestCount:
          (customer?['pending_requests'] as List<dynamic>?)?.length ?? 0,
    );
  }
}
