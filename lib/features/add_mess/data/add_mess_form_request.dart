// Request bodies for PATCH /messes/drafts/{basic,services,timings,packages}.
// Keys match the backend schemas (app/features/messes/schemas.py).

class AddMessTimingRequest {
  const AddMessTimingRequest({
    required this.foodServiceId,
    required this.startTime,
    required this.endTime,
  });

  final int foodServiceId;

  /// Backend-friendly time value, for example 08:00.
  final String startTime;

  /// Backend-friendly time value, for example 10:00.
  final String endTime;

  Map<String, dynamic> toJson() {
    return {
      'food_type_id': foodServiceId,
      'start_time': startTime,
      'end_time': endTime,
    };
  }
}

class AddMessOffDayRequest {
  const AddMessOffDayRequest({
    required this.foodServiceId,
    required this.offDay,
  });

  final int foodServiceId;

  /// Example: monday, tuesday, wednesday.
  final String offDay;

  Map<String, dynamic> toJson() {
    return {'food_type_id': foodServiceId, 'off_day': offDay};
  }
}

class MonthlyPackageConfigRequest {
  const MonthlyPackageConfigRequest({
    required this.packageTypeId,
    required this.foodServiceId,
    required this.monthlyCoins,
    required this.isCarryForward,
    required this.carryForwardLimit,
    required this.isExtendable,
    required this.extendedDays,
  });

  final int packageTypeId; // the Monthly id from GET /masters
  final int foodServiceId;
  final int monthlyCoins;
  final bool isCarryForward;
  final int carryForwardLimit;
  final bool isExtendable;
  final int extendedDays;

  Map<String, dynamic> toJson() {
    return {
      'package_type_id': packageTypeId,
      'food_type_id': foodServiceId,
      'monthly_coins': monthlyCoins,
      'is_carry_forward': isCarryForward,
      'carry_forward_points': carryForwardLimit,
      'is_extendable': isExtendable,
      'extended_days': extendedDays,
    };
  }
}

class FlexiblePackageConfigRequest {
  const FlexiblePackageConfigRequest({
    required this.packageTypeId,
    required this.foodServiceId,
  });

  final int packageTypeId; // the Flexible id from GET /masters
  final int foodServiceId;

  Map<String, dynamic> toJson() {
    return {'package_type_id': packageTypeId, 'food_type_id': foodServiceId};
  }
}

class AddMessBasicDraftRequest {
  const AddMessBasicDraftRequest({
    required this.messName,
    required this.messAddress,
    required this.messDescription,
    required this.messPhone,
    required this.messCity,
    required this.messPincode,
  });

  final String messName;
  final String messAddress;
  final String messDescription;
  final String messPhone;
  final String messCity;
  final String messPincode;

  Map<String, dynamic> toJson() {
    return {
      'name': messName,
      'address': messAddress,
      'description': messDescription,
      'phone': messPhone,
      'city': messCity,
      'pincode': messPincode,
    };
  }
}

class AddMessServiceOptionsDraftRequest {
  const AddMessServiceOptionsDraftRequest({
    required this.foodServiceId,
    required this.foodVegNonVegTypeId,
    required this.foodServiceTypeId,
  });

  final List<int> foodServiceId;
  final List<int> foodVegNonVegTypeId;
  final List<int> foodServiceTypeId;

  Map<String, dynamic> toJson() {
    return {
      'food_type_id': foodServiceId,
      'service_type_id': foodVegNonVegTypeId,
      'service_offered_id': foodServiceTypeId,
    };
  }
}

class AddMessTimingsDraftRequest {
  const AddMessTimingsDraftRequest({
    required this.serviceTimings,
    required this.foodTypeOffDays,
  });

  final List<AddMessTimingRequest> serviceTimings;
  final List<AddMessOffDayRequest> foodTypeOffDays;

  Map<String, dynamic> toJson() {
    return {
      'timings': serviceTimings
          .map((timing) => timing.toJson())
          .toList(),
      'off_days': foodTypeOffDays
          .map((offDay) => offDay.toJson())
          .toList(),
    };
  }
}

class AddMessPackagesDraftRequest {
  const AddMessPackagesDraftRequest({
    required this.packageTypeId,
    required this.monthlyPackagesConfig,
    required this.flexiblePackagesConfig,
    this.comboConfigs = const [],
  });

  final List<int> packageTypeId;
  final List<MonthlyPackageConfigRequest> monthlyPackagesConfig;
  final List<FlexiblePackageConfigRequest> flexiblePackagesConfig;

  /// Combo packages (items of `combo_configs`): always the FULL list, so a saved combo is
  /// never lost or doubled.
  final List<Map<String, dynamic>> comboConfigs;

  Map<String, dynamic> toJson() {
    return {
      'package_type_id': packageTypeId,
      'monthly_configs': monthlyPackagesConfig
          .map((config) => config.toJson())
          .toList(),
      'flexible_configs': flexiblePackagesConfig
          .map((config) => config.toJson())
          .toList(),
      'combo_configs': comboConfigs,
    };
  }
}
