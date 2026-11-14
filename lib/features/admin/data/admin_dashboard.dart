import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';

/// `GET /admin/dashboard`: the counts shown on the admin home.
class AdminDashboard {
  const AdminDashboard({
    required this.totalUsers,
    required this.totalMesses,
    required this.pendingMessVerifications,
    required this.verifiedMesses,
    required this.rejectedMesses,
    required this.activeMonthlyWallets,
    required this.activeFlexibleWallets,
    required this.pendingMonthlyRequests,
    required this.pendingFlexibleRequests,
    required this.todayScans,
    required this.expiredMonthlyWallets,
    required this.expiredFlexibleWallets,
  });

  final int totalUsers;
  final int totalMesses;
  final int pendingMessVerifications;
  final int verifiedMesses;
  final int rejectedMesses;
  final int activeMonthlyWallets;
  final int activeFlexibleWallets;
  final int pendingMonthlyRequests;
  final int pendingFlexibleRequests;
  final int todayScans;
  final int expiredMonthlyWallets;
  final int expiredFlexibleWallets;

  factory AdminDashboard.fromJson(Map<String, dynamic> json) {
    return AdminDashboard(
      totalUsers: asInt(json['total_users']),
      totalMesses: asInt(json['total_messes']),
      pendingMessVerifications: asInt(json['pending_mess_verifications']),
      verifiedMesses: asInt(json['verified_messes']),
      rejectedMesses: asInt(json['rejected_messes']),
      activeMonthlyWallets: asInt(json['active_monthly_wallets']),
      activeFlexibleWallets: asInt(json['active_flexible_wallets']),
      pendingMonthlyRequests: asInt(json['pending_monthly_requests']),
      pendingFlexibleRequests: asInt(json['pending_flexible_requests']),
      todayScans: asInt(json['today_scans']),
      expiredMonthlyWallets: asInt(json['expired_monthly_wallets']),
      expiredFlexibleWallets: asInt(json['expired_flexible_wallets']),
    );
  }
}
