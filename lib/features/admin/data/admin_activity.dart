import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';

/// A row of `GET /admin/package-requests/{monthly|flexible}`.
class AdminPackageRequest {
  const AdminPackageRequest({
    required this.requestId,
    required this.userId,
    required this.userEmail,
    required this.messId,
    required this.messName,
    required this.packageTypeId,
    required this.foodTypeIds,
    required this.serviceOfferedIds,
    required this.serviceTypeIds,
    required this.status,
    required this.requestedAt,
    required this.expiresAt,
    required this.cancelUntilAt,
    required this.respondedAt,
    required this.rejectionReason,
    required this.noOfDaysRequested,
    required this.noOfCoinsRequested,
  });

  final int requestId;
  final int userId;
  final String? userEmail;
  final int messId;
  final String? messName;
  final int packageTypeId;
  final List<int> foodTypeIds;
  final List<int> serviceOfferedIds;
  final List<int> serviceTypeIds;
  final String status;
  final DateTime? requestedAt;
  final DateTime? expiresAt;
  final DateTime? cancelUntilAt;
  final DateTime? respondedAt;
  final String? rejectionReason;

  /// Only flexible requests carry these.
  final int? noOfDaysRequested;
  final int? noOfCoinsRequested;

  factory AdminPackageRequest.fromJson(Map<String, dynamic> json) {
    return AdminPackageRequest(
      requestId: asInt(json['request_id']),
      userId: asInt(json['user_id']),
      userEmail: asStringOrNull(json['user_email']),
      messId: asInt(json['mess_id']),
      messName: asStringOrNull(json['mess_name']),
      packageTypeId: asInt(json['package_type_id']),
      foodTypeIds: asIntList(json['food_type_ids']),
      serviceOfferedIds: asIntList(json['service_offered_ids']),
      serviceTypeIds: asIntList(json['service_type_ids']),
      status: asString(json['status']),
      requestedAt: parseDateTime(json['requested_at']),
      expiresAt: parseDateTime(json['expires_at']),
      cancelUntilAt: parseDateTime(json['cancel_until_at']),
      respondedAt: parseDateTime(json['responded_at']),
      rejectionReason: asStringOrNull(json['rejection_reason']),
      noOfDaysRequested: asIntOrNull(json['no_of_days_requested']),
      noOfCoinsRequested: asIntOrNull(json['no_of_coins_requested']),
    );
  }
}

/// A row of `GET /admin/wallets/{monthly|flexible}`.
///
/// [walletId] is the wallet itself; [walletTypeId] is the wallet type (1 monthly, 2
/// flexible); [memberId] is the member that can be blocked or unblocked (null when the
/// wallet has no member).
class AdminWallet {
  const AdminWallet({
    required this.walletKind,
    required this.walletId,
    required this.walletTypeId,
    required this.memberId,
    required this.requestId,
    required this.previousWalletId,
    required this.userId,
    required this.userEmail,
    required this.messId,
    required this.messName,
    required this.packageTypeId,
    required this.foodTypeId,
    required this.serviceOfferedId,
    required this.serviceTypeId,
    required this.totalCoins,
    required this.carriedForwardCoins,
    required this.startDate,
    required this.endDate,
    required this.expiryDate,
    required this.activationDeadline,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// `monthly` or `flexible`.
  final String walletKind;
  final int walletId;
  final int walletTypeId;
  final int? memberId;
  final int requestId;
  final int? previousWalletId;
  final int userId;
  final String? userEmail;
  final int messId;
  final String messName;
  final int packageTypeId;
  final int foodTypeId;
  final int serviceOfferedId;
  final int serviceTypeId;
  final int totalCoins;
  final int carriedForwardCoins;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? expiryDate;
  final DateTime? activationDeadline;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isMonthly => walletKind == 'monthly';
  bool get isFrozen => status == 'frozen';

  factory AdminWallet.fromJson(Map<String, dynamic> json) {
    return AdminWallet(
      walletKind: asString(json['wallet_kind']),
      walletId: asInt(json['wallet_id']),
      walletTypeId: asInt(json['wallet_type_id']),
      memberId: asIntOrNull(json['member_id']),
      requestId: asInt(json['request_id']),
      previousWalletId: asIntOrNull(json['previous_wallet_id']),
      userId: asInt(json['user_id']),
      userEmail: asStringOrNull(json['user_email']),
      messId: asInt(json['mess_id']),
      messName: asString(json['mess_name']),
      packageTypeId: asInt(json['package_type_id']),
      foodTypeId: asInt(json['food_type_id']),
      serviceOfferedId: asInt(json['service_offered_id']),
      serviceTypeId: asInt(json['service_type_id']),
      totalCoins: asInt(json['total_coins']),
      carriedForwardCoins: asInt(json['carried_forward_coins']),
      startDate: parseDateTime(json['start_date']),
      endDate: parseDateTime(json['end_date']),
      expiryDate: parseDateTime(json['expiry_date']),
      activationDeadline: parseDateTime(json['activation_deadline']),
      status: asString(json['status']),
      createdAt: parseDateTime(json['created_at']),
      updatedAt: parseDateTime(json['updated_at']),
    );
  }
}

/// A row of `GET /admin/transactions` (one QR scan that spent a coin).
class AdminTransaction {
  const AdminTransaction({
    required this.transactionId,
    required this.walletId,
    required this.userId,
    required this.userEmail,
    required this.messId,
    required this.messName,
    required this.foodTypeId,
    required this.serviceOfferedId,
    required this.serviceTypeId,
    required this.packageTypeId,
    required this.coinsDeducted,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.scanDate,
    required this.scannedAt,
    required this.createdAt,
  });

  final int transactionId;
  final int walletId;
  final int userId;
  final String? userEmail;
  final int messId;
  final String? messName;
  final int foodTypeId;
  final int serviceOfferedId;
  final int serviceTypeId;
  final int packageTypeId;
  final int coinsDeducted;
  final int balanceBefore;
  final int balanceAfter;
  final DateTime? scanDate;
  final DateTime? scannedAt;
  final DateTime? createdAt;

  factory AdminTransaction.fromJson(Map<String, dynamic> json) {
    return AdminTransaction(
      transactionId: asInt(json['transaction_id']),
      walletId: asInt(json['wallet_id']),
      userId: asInt(json['user_id']),
      userEmail: asStringOrNull(json['user_email']),
      messId: asInt(json['mess_id']),
      messName: asStringOrNull(json['mess_name']),
      foodTypeId: asInt(json['food_type_id']),
      serviceOfferedId: asInt(json['service_offered_id']),
      serviceTypeId: asInt(json['service_type_id']),
      packageTypeId: asInt(json['package_type_id']),
      coinsDeducted: asInt(json['coins_deducted']),
      balanceBefore: asInt(json['balance_before']),
      balanceAfter: asInt(json['balance_after']),
      scanDate: parseDateTime(json['scan_date']),
      scannedAt: parseDateTime(json['scanned_at']),
      createdAt: parseDateTime(json['created_at']),
    );
  }
}

/// The answer of a block or unblock call.
class AdminMemberAction {
  const AdminMemberAction({
    required this.message,
    required this.memberId,
    required this.walletId,
    required this.status,
  });

  final String message;
  final int memberId;
  final int? walletId;
  final String status;

  factory AdminMemberAction.fromJson(Map<String, dynamic> json) {
    return AdminMemberAction(
      message: asString(json['message']),
      memberId: asInt(json['member_id']),
      walletId: asIntOrNull(json['wallet_id']),
      status: asString(json['status']),
    );
  }
}
