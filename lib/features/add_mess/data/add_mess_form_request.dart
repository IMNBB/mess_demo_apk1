// Request model for the Add Mess form submit API.
class AddMessFormRequest {
  const AddMessFormRequest({
    required this.messName,
    required this.messPhone,
    required this.messAddress,
    required this.messCity,
    required this.messPincode,
    required this.messDescription,
    required this.foodServiceId,
    required this.foodVegNonVegTypeId,
    required this.foodServiceTypeId,
    required this.serviceTimings,
    required this.foodTypeOffDays,
    required this.packageTypeId,
    required this.monthlyPackagesConfig,
    required this.flexiblePackagesConfig,
  });

  final String messName;
  final String messPhone;
  final String messAddress;
  final String messCity;
  final String messPincode;
  final String messDescription;

  /// Breakfast/lunch/dinner ids.
  final List<int> foodServiceId;

  /// Veg/non-veg ids.
  final List<int> foodVegNonVegTypeId;

  /// Dine-in/delivery ids.
  final List<int> foodServiceTypeId;

  final List<AddMessTimingRequest> serviceTimings;
  final List<AddMessOffDayRequest> foodTypeOffDays;

  /// Monthly/flexible ids.
  final List<int> packageTypeId;

  final List<MonthlyPackageConfigRequest> monthlyPackagesConfig;
  final List<FlexiblePackageConfigRequest> flexiblePackagesConfig;

  Map<String, dynamic> toJson() {
    return {
      'mess_name': messName,
      'mess_phone': messPhone,
      'mess_address': messAddress,
      'mess_city': messCity,
      'mess_pincode': messPincode,
      'mess_description': messDescription,
      'food_service_id': foodServiceId,
      'food_veg_non_veg_type_id': foodVegNonVegTypeId,
      'food_service_type_id': foodServiceTypeId,
      'service_timings': serviceTimings
          .map((timing) => timing.toJson())
          .toList(),
      'food_type_off_days': foodTypeOffDays
          .map((offDay) => offDay.toJson())
          .toList(),
      'package_type_id': packageTypeId,
      'monthly_packages_config': monthlyPackagesConfig
          .map((config) => config.toJson())
          .toList(),
      'flexible_packages_config': flexiblePackagesConfig
          .map((config) => config.toJson())
          .toList(),
    };
  }
}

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
    required this.foodServiceId,
    required this.monthlyCoins,
    required this.isCarryForward,
    required this.carryForwardLimit,
    required this.isExtendable,
    required this.extendedDays,
  });

  final int foodServiceId;
  final int monthlyCoins;
  final bool isCarryForward;
  final int carryForwardLimit;
  final bool isExtendable;
  final int extendedDays;

  Map<String, dynamic> toJson() {
    return {
      'package_type_id': 1,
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
  const FlexiblePackageConfigRequest({required this.foodServiceId});

  final int foodServiceId;

  Map<String, dynamic> toJson() {
    return {'package_type_id': 2, 'food_type_id': foodServiceId};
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
      'mess_name': messName,
      'mess_address': messAddress,
      'mess_description': messDescription,
      'mess_phone': messPhone,
      'mess_city': messCity,
      'mess_pincode': messPincode,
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
      'food_service_id': foodServiceId,
      'food_veg_non_veg_type_id': foodVegNonVegTypeId,
      'food_service_type_id': foodServiceTypeId,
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
      'service_timings': serviceTimings
          .map((timing) => timing.toJson())
          .toList(),
      'food_type_off_days': foodTypeOffDays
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
  });

  final List<int> packageTypeId;
  final List<MonthlyPackageConfigRequest> monthlyPackagesConfig;
  final List<FlexiblePackageConfigRequest> flexiblePackagesConfig;

  Map<String, dynamic> toJson() {
    return {
      'package_type_id': packageTypeId,
      'monthly_packages_config': monthlyPackagesConfig
          .map((config) => config.toJson())
          .toList(),
      'flexible_packages_config': flexiblePackagesConfig
          .map((config) => config.toJson())
          .toList(),
    };
  }
}
