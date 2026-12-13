/// Body of `POST /monthly_package_request/mess/{mess_id}/monthly_request`.
/// One request = ONE food type, one service offered, one service type, one package type.
class MonthlyPackageRequest {
  const MonthlyPackageRequest({
    this.foodTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
    required this.packageTypeId,
    this.monthlyConfigId,
  });

  /// PositiveInt, never send 0. Left out only for a combo (named by [monthlyConfigId]).
  final int? foodTypeId;

  /// Combo package: the package asked for (`monthly_config_id` of the combo). A combo is
  /// always requested by it.
  final String? monthlyConfigId;
  final int serviceTypeId; // NonNegativeInt, 0 (Veg) is allowed
  final int serviceOfferedId; // PositiveInt
  final int packageTypeId; // must be 1 (Monthly)

  Map<String, dynamic> toJson() => {
    if (foodTypeId != null) 'food_type_id': foodTypeId,
    if (monthlyConfigId != null) 'monthly_config_id': monthlyConfigId,
    'service_type_id': serviceTypeId,
    'service_offered_id': serviceOfferedId,
    'package_type_id': packageTypeId,
  };
}
