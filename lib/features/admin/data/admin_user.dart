import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';

/// A row of `GET /admin/users`.
///
/// The backend list row has no `account_type` field, so only the role is available here
/// (reported as a gap in the admin list contract).
class AdminUser {
  const AdminUser({
    required this.userId,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.phoneNumber,
    required this.isEmailVerified,
    required this.isLocked,
    required this.createdAt,
  });

  final String userId;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String? phoneNumber;
  final bool isEmailVerified;
  final bool isLocked;
  final DateTime? createdAt;

  String get fullName => '$firstName $lastName'.trim();

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      userId: asString(json['user_id']),
      email: asString(json['email']),
      firstName: asString(json['first_name']),
      lastName: asString(json['last_name']),
      role: asString(json['role']),
      phoneNumber: asStringOrNull(json['phone_number']),
      isEmailVerified: asBool(json['is_email_verified']),
      isLocked: asBool(json['is_locked']),
      createdAt: parseDateTime(json['created_at']),
    );
  }
}

/// `GET /admin/users/{id}`: the list row plus the activity counts.
class AdminUserDetail extends AdminUser {
  const AdminUserDetail({
    required super.userId,
    required super.email,
    required super.firstName,
    required super.lastName,
    required super.role,
    required super.phoneNumber,
    required super.isEmailVerified,
    required super.isLocked,
    required super.createdAt,
    required this.activeMonthlyWallets,
    required this.activeFlexibleWallets,
    required this.pendingMonthlyRequests,
    required this.pendingFlexibleRequests,
    required this.totalScans,
    this.memberships = const <AdminMembership>[],
  });

  /// Monthly and flexible memberships of this user (empty when the server sends none).
  final List<AdminMembership> memberships;

  final int activeMonthlyWallets;
  final int activeFlexibleWallets;
  final int pendingMonthlyRequests;
  final int pendingFlexibleRequests;
  final int totalScans;

  factory AdminUserDetail.fromJson(Map<String, dynamic> json) {
    return AdminUserDetail(
      userId: asString(json['user_id']),
      email: asString(json['email']),
      firstName: asString(json['first_name']),
      lastName: asString(json['last_name']),
      role: asString(json['role']),
      phoneNumber: asStringOrNull(json['phone_number']),
      isEmailVerified: asBool(json['is_email_verified']),
      isLocked: asBool(json['is_locked']),
      createdAt: parseDateTime(json['created_at']),
      activeMonthlyWallets: asInt(json['active_monthly_wallets']),
      activeFlexibleWallets: asInt(json['active_flexible_wallets']),
      pendingMonthlyRequests: asInt(json['pending_monthly_requests']),
      pendingFlexibleRequests: asInt(json['pending_flexible_requests']),
      totalScans: asInt(json['total_scans']),
      memberships: [
        for (final item in asList(json['memberships']))
          if (item is Map<String, dynamic>) AdminMembership.fromJson(item),
      ],
    );
  }
}

/// Answer of `PATCH /admin/users/{id}/block` and `/unblock`.
class AdminAccountAction {
  const AdminAccountAction({
    required this.message,
    required this.userId,
    required this.isLocked,
  });

  final String message;
  final String userId;
  final bool isLocked;

  factory AdminAccountAction.fromJson(Map<String, dynamic> json) {
    return AdminAccountAction(
      message: asString(json['message']),
      userId: asString(json['user_id']),
      isLocked: asBool(json['is_locked']),
    );
  }
}

/// One entry of `memberships` in `GET /admin/users/{id}`.
///
/// [memberId] is only used for the block / unblock call and is never shown.
class AdminMembership {
  const AdminMembership({
    required this.memberId,
    required this.packageKind,
    required this.messId,
    required this.messName,
    required this.foodTypeName,
    required this.serviceOfferedName,
    required this.serviceTypeName,
    required this.packageTypeName,
    required this.status,
    required this.walletStatus,
    required this.coinsLeft,
    required this.endDate,
    required this.canBlock,
    required this.canUnblock,
  });

  final String memberId;

  /// `monthly` or `flexible`.
  final String packageKind;
  final String messId;
  final String messName;
  final String foodTypeName;
  final String serviceOfferedName;
  final String serviceTypeName;
  final String packageTypeName;
  final String status;
  final String? walletStatus;
  final int? coinsLeft;
  final DateTime? endDate;
  final bool canBlock;
  final bool canUnblock;

  bool get isMonthly => packageKind == 'monthly';

  factory AdminMembership.fromJson(Map<String, dynamic> json) {
    return AdminMembership(
      memberId: asString(json['member_id']),
      packageKind: asString(json['package_kind']),
      messId: asString(json['mess_id']),
      messName: asString(json['mess_name']),
      foodTypeName: asString(json['food_type_name']),
      serviceOfferedName: asString(json['service_offered_name']),
      serviceTypeName: asString(json['service_type_name']),
      packageTypeName: asString(json['package_type_name']),
      status: asString(json['status']),
      walletStatus: asStringOrNull(json['wallet_status']),
      coinsLeft: asIntOrNull(json['coins_left']),
      endDate: parseDateTime(json['end_date']),
      canBlock: asBool(json['can_block']),
      canUnblock: asBool(json['can_unblock']),
    );
  }
}
