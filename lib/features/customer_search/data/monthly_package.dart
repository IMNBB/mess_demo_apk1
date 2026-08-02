class MonthlyPackage {
  const MonthlyPackage({
    required this.packageTypeId,
    required this.monthlyCoins,
    required this.isCarryForward,
    required this.isExtendable,
    required this.extendedDays,
    required this.carryForwardPoints,
    required this.isActive,
    required this.foodTypeId,
  });

  final int packageTypeId;
  final int monthlyCoins;
  final bool isCarryForward;
  final bool isExtendable;
  final int extendedDays;
  final int carryForwardPoints;
  final bool isActive;
  final int foodTypeId;

  factory MonthlyPackage.fromJson(Map<String, dynamic> json) {
    return MonthlyPackage(
      packageTypeId: json['package_type_id'] as int,
      monthlyCoins: json['monthly_coins'] as int,
      isCarryForward: json['is_carry_forward'] as bool,
      isExtendable: json['is_extendable'] as bool,
      extendedDays: json['extended_days'] as int,
      carryForwardPoints: json['carry_forward_points'] as int,
      isActive: json['is_active'] as bool,
      foodTypeId: json['food_type_id'] as int,
    );
  }
}