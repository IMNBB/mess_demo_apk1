class MonthlyRequestFoodTypeResponse {
  const MonthlyRequestFoodTypeResponse({
    required this.foodTypeId,
    this.foodTypeName,
  });

  final int foodTypeId;
  final String? foodTypeName;

  factory MonthlyRequestFoodTypeResponse.fromJson(Map<String, dynamic> json) {
    return MonthlyRequestFoodTypeResponse(
      foodTypeId: json['food_type_id'] as int,
      foodTypeName: json['food_type_name'] as String?,
    );
  }
}

class MonthlyRequestServiceTypeResponse {
  const MonthlyRequestServiceTypeResponse({
    required this.serviceTypeId,
    this.typeName,
  });

  final int serviceTypeId;
  final String? typeName;

  factory MonthlyRequestServiceTypeResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return MonthlyRequestServiceTypeResponse(
      serviceTypeId: json['service_type_id'] as int,
      typeName: json['type_name'] as String?,
    );
  }
}

class MonthlyRequestServiceOfferedResponse {
  const MonthlyRequestServiceOfferedResponse({
    required this.serviceOfferedId,
    this.foodServiceTypeName,
  });

  final int serviceOfferedId;
  final String? foodServiceTypeName;

  factory MonthlyRequestServiceOfferedResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return MonthlyRequestServiceOfferedResponse(
      serviceOfferedId: json['service_offered_id'] as int,
      foodServiceTypeName: json['food_service_type_name'] as String?,
    );
  }
}

class PackageTypeResponse {
  const PackageTypeResponse({
    required this.packageTypeId,
    required this.packageTypeName,
  });

  final int packageTypeId;
  final String packageTypeName;

  factory PackageTypeResponse.fromJson(Map<String, dynamic> json) {
    return PackageTypeResponse(
      packageTypeId: json['package_type_id'] as int,
      packageTypeName: json['package_type_name'] as String,
    );
  }
}
