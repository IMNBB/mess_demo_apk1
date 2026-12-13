import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';

/// One row of `GET /customers/monthly-wallets` or `GET /customers/flexible-wallets`.
/// One model for both lists (the same [RequestKind] enum as the request lists): the
/// monthly-only fields are null or 0 on a flexible row. Every field except the id and
/// the numbers is optional, so an older or odd row never crashes the screen.
class MyWallet {
  const MyWallet({
    required this.kind,
    required this.walletId,
    this.messId,
    this.messName,
    this.foodTypeId,
    this.foodTypeName,
    this.serviceOfferedName,
    this.serviceTypeName,
    this.packageTypeName,
    required this.status,
    this.coinsLeft = 0,
    this.coinsUsed = 0,
    this.coinsGranted = 0,
    this.carriedForwardCoins = 0,
    this.carriedForwardToNext = 0,
    this.startDate,
    this.endDate,
    this.daysLeft,
    this.activateBy,
    this.meals = const MealList(),
  });

  final RequestKind kind;
  final String walletId;
  final String? messId;
  final String? messName;
  final int? foodTypeId;
  final String? foodTypeName;
  final String? serviceOfferedName;
  final String? serviceTypeName;
  final String? packageTypeName;

  /// `active`, `frozen` (shown as Blocked), `expired`, `carried_forward` or `cancelled`.
  final String status;
  final int coinsLeft;
  final int coinsUsed;
  final int coinsGranted;

  /// Coins brought in from an older wallet (0 for flexible).
  final int carriedForwardCoins;

  /// On a `carried_forward` row: the coins moved on to the next wallet.
  final int carriedForwardToNext;
  final DateTime? startDate;

  /// The last valid day (null while a monthly wallet is not started).
  final DateTime? endDate;
  final int? daysLeft;

  /// Monthly wallet not started yet: the last day to scan and start it.
  final DateTime? activateBy;

  /// The meals the wallet covers (`meal_ids`, `meal_names`, `is_combo`); a combo has 2 or more.
  final MealList meals;

  /// "Lunch + Dinner" for a combo, else the single meal name.
  String? get mealLabel => meals.label ?? foodTypeName;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static int? _int(Object? value) => value is num ? value.toInt() : null;

  factory MyWallet.fromJson(RequestKind kind, Map<String, dynamic> json) {
    return MyWallet(
      kind: kind,
      walletId: json['wallet_id'] as String,
      messId: json['mess_id'] as String?,
      messName: json['mess_name'] as String?,
      foodTypeId: _int(json['food_type_id']),
      foodTypeName: json['food_type_name'] as String?,
      serviceOfferedName: json['service_offered_name'] as String?,
      serviceTypeName: json['service_type_name'] as String?,
      packageTypeName: json['package_type_name'] as String?,
      status: json['status'] as String? ?? 'active',
      coinsLeft: _int(json['coins_left']) ?? 0,
      coinsUsed: _int(json['coins_used']) ?? 0,
      coinsGranted: _int(json['coins_granted']) ?? 0,
      carriedForwardCoins: _int(json['carried_forward_coins']) ?? 0,
      carriedForwardToNext: _int(json['carried_forward_to_next']) ?? 0,
      startDate: _date(json['start_date']),
      endDate: _date(json['end_date']),
      daysLeft: _int(json['days_left']),
      activateBy: _date(json['activate_by']),
      meals: MealList.fromJson(json),
    );
  }
}

/// One row of a wallet's scan history.
class WalletScan {
  const WalletScan({
    required this.scanLogId,
    required this.scannedAt,
    this.mealName,
    this.coinsDeducted = 0,
    this.balanceAfter,
  });

  final String scanLogId;

  /// The server sends UTC; shown in the phone's local time.
  final DateTime scannedAt;
  final String? mealName;
  final int coinsDeducted;
  final int? balanceAfter;

  factory WalletScan.fromJson(Map<String, dynamic> json) {
    return WalletScan(
      scanLogId: json['scan_log_id'] as String,
      scannedAt: DateTime.parse(json['scanned_at'] as String),
      mealName: json['meal_name'] as String?,
      coinsDeducted: (json['coins_deducted'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt(),
    );
  }
}
