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

  final int userId;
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
      userId: asInt(json['user_id']),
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
  });

  final int activeMonthlyWallets;
  final int activeFlexibleWallets;
  final int pendingMonthlyRequests;
  final int pendingFlexibleRequests;
  final int totalScans;

  factory AdminUserDetail.fromJson(Map<String, dynamic> json) {
    return AdminUserDetail(
      userId: asInt(json['user_id']),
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
    );
  }
}
