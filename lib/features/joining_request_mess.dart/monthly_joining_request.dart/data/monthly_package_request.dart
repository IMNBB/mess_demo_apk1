/// Body of `POST /monthly_package_request/mess/{mess_id}/monthly_request`.
/// One request = ONE food type, one service offered, one service type, one package type.
class MonthlyPackageRequest {
  const MonthlyPackageRequest({
    required this.foodTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
    required this.packageTypeId,
  });

  final int foodTypeId; // PositiveInt, never send 0
  final int serviceTypeId; // NonNegativeInt, 0 (Veg) is allowed
  final int serviceOfferedId; // PositiveInt
  final int packageTypeId; // must be 1 (Monthly)

  Map<String, dynamic> toJson() => {
    'food_type_id': foodTypeId,
    'service_type_id': serviceTypeId,
    'service_offered_id': serviceOfferedId,
    'package_type_id': packageTypeId,
  };
}
