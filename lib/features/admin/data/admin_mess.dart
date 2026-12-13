import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';

/// An id with its display name (food type, service offered, service type, package type).
class AdminNamedItem {
  const AdminNamedItem({required this.id, required this.name});

  final int id;
  final String name;
}

class AdminMessTiming {
  const AdminMessTiming({
    required this.foodTypeId,
    required this.startTime,
    required this.endTime,
  });

  final int? foodTypeId;
  final String startTime;
  final String endTime;
}

class AdminOffDay {
  const AdminOffDay({required this.foodTypeId, required this.offDay});

  final int foodTypeId;
  final String offDay;
}

class AdminMonthlyConfig {
  const AdminMonthlyConfig({
    required this.packageTypeId,
    required this.foodTypeId,
    required this.monthlyCoins,
    required this.isCarryForward,
    required this.carryForwardPoints,
    required this.isExtendable,
    required this.extendedDays,
    required this.isActive,
  });

  final int packageTypeId;
  final int foodTypeId;
  final int monthlyCoins;
  final bool isCarryForward;
  final int carryForwardPoints;
  final bool isExtendable;
  final int extendedDays;
  final bool isActive;
}

class AdminFlexibleConfig {
  const AdminFlexibleConfig({
    required this.packageTypeId,
    required this.foodTypeId,
    required this.isActive,
  });

  final int packageTypeId;
  final int foodTypeId;
  final bool isActive;
}

/// A combo package: one price for two or more meals (`combo_packages_config`).
class AdminComboConfig {
  const AdminComboConfig({
    required this.packageTypeId,
    required this.foodTypeIds,
    required this.monthlyCoins,
    required this.validityDays,
    required this.isCarryForward,
    required this.carryForwardPoints,
    required this.isExtendable,
    required this.extendedDays,
    required this.isActive,
  });

  final int packageTypeId;
  final List<int> foodTypeIds;
  final int monthlyCoins;
  final int? validityDays;
  final bool isCarryForward;
  final int carryForwardPoints;
  final bool isExtendable;
  final int extendedDays;
  final bool isActive;
}

/// A mess as returned by `GET /verify/messes` and `GET /verify/messes/{id}`.
///
/// The admin endpoints keep the older JSON key names (`mess_name`, `food_services`,
/// `service_timings`, ...); they are read exactly as the server sends them.
class AdminMess {
  const AdminMess({
    required this.messId,
    required this.name,
    required this.address,
    required this.description,
    required this.phone,
    required this.city,
    required this.pincode,
    required this.isVerified,
    required this.verificationStatus,
    required this.rejectionReason,
    required this.verifiedAt,
    required this.rejectedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.ownerName,
    required this.ownerEmail,
    required this.foodTypes,
    required this.servicesOffered,
    required this.serviceTypes,
    required this.timings,
    required this.offDays,
    required this.packageTypes,
    required this.monthlyConfigs,
    required this.flexibleConfigs,
    this.comboConfigs = const [],
  });

  final String messId;
  final String name;
  final String address;
  final String description;
  final String? phone;
  final String city;
  final int pincode;
  final bool isVerified;

  /// `pending`, `verified` or `rejected`.
  final String verificationStatus;
  final String? rejectionReason;
  final DateTime? verifiedAt;
  final DateTime? rejectedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? ownerName;
  final String? ownerEmail;
  final List<AdminNamedItem> foodTypes;
  final List<AdminNamedItem> servicesOffered;
  final List<AdminNamedItem> serviceTypes;
  final List<AdminMessTiming> timings;
  final List<AdminOffDay> offDays;
  final List<AdminNamedItem> packageTypes;
  final List<AdminMonthlyConfig> monthlyConfigs;
  final List<AdminFlexibleConfig> flexibleConfigs;
  final List<AdminComboConfig> comboConfigs;

  bool get isPending => verificationStatus == 'pending';
  bool get isRejected => verificationStatus == 'rejected';

  /// Verify is offered for Pending and Rejected messes (spec rule 8).
  bool get canVerify => isPending || isRejected;

  /// Reject is offered for Pending messes only (spec rule 9, D-158).
  bool get canReject => isPending;

  /// Name of a food type id, falling back to `Food type <id>`.
  String foodTypeName(int id) {
    for (final item in foodTypes) {
      if (item.id == id) {
        return item.name;
      }
    }
    return 'Food type $id';
  }

  /// Name of a package type id, falling back to `Package <id>`.
  String packageTypeName(int id) {
    for (final item in packageTypes) {
      if (item.id == id) {
        return item.name;
      }
    }
    return 'Package $id';
  }

  factory AdminMess.fromJson(Map<String, dynamic> json) {
    List<AdminNamedItem> items(String key, String idKey, String nameKey) => [
      for (final raw in asList(json[key]))
        AdminNamedItem(
          id: asInt(asMap(raw)[idKey]),
          name: asString(asMap(raw)[nameKey]),
        ),
    ];

    return AdminMess(
      messId: asString(json['mess_id']),
      name: asString(json['mess_name']),
      address: asString(json['mess_address']),
      description: asString(json['mess_description']),
      phone: asStringOrNull(json['mess_phone']),
      city: asString(json['mess_city']),
      pincode: asInt(json['mess_pincode']),
      isVerified: asBool(json['is_verified']),
      verificationStatus: asString(json['verification_status'], 'pending'),
      rejectionReason: asStringOrNull(json['verification_rejection_reason']),
      verifiedAt: parseDateTime(json['verified_at']),
      rejectedAt: parseDateTime(json['rejected_at']),
      createdAt: parseDateTime(json['created_at']),
      updatedAt: parseDateTime(json['updated_at']),
      ownerName: asStringOrNull(json['owner_name']),
      ownerEmail: asStringOrNull(json['owner_email']),
      foodTypes: items('food_services', 'food_type_id', 'food_type_name'),
      servicesOffered: items(
        'food_service_types',
        'food_service_type_id',
        'food_service_type_name',
      ),
      serviceTypes: items('food_veg_non_veg_types', 'type_id', 'type_name'),
      timings: [
        for (final raw in asList(json['service_timings']))
          AdminMessTiming(
            foodTypeId: asIntOrNull(asMap(raw)['food_type_id']),
            startTime: asString(asMap(raw)['start_time']),
            endTime: asString(asMap(raw)['end_time']),
          ),
      ],
      offDays: [
        for (final raw in asList(json['food_type_schedules']))
          AdminOffDay(
            foodTypeId: asInt(asMap(raw)['food_type_id']),
            offDay: asString(asMap(raw)['off_day']),
          ),
      ],
      packageTypes: items('package_types', 'package_type_id', 'package_name'),
      monthlyConfigs: [
        for (final raw in asList(json['monthly_packages_config']))
          AdminMonthlyConfig(
            packageTypeId: asInt(asMap(raw)['package_type_id']),
            foodTypeId: asInt(asMap(raw)['food_type_id']),
            monthlyCoins: asInt(asMap(raw)['monthly_coins']),
            isCarryForward: asBool(asMap(raw)['is_carry_forward']),
            carryForwardPoints: asInt(asMap(raw)['carry_forward_points']),
            isExtendable: asBool(asMap(raw)['is_extendable']),
            extendedDays: asInt(asMap(raw)['extended_days']),
            isActive: asBool(asMap(raw)['is_active']),
          ),
      ],
      flexibleConfigs: [
        for (final raw in asList(json['flexible_packages_config']))
          AdminFlexibleConfig(
            packageTypeId: asInt(asMap(raw)['package_type_id']),
            foodTypeId: asInt(asMap(raw)['food_type_id']),
            isActive: asBool(asMap(raw)['is_active']),
          ),
      ],
      comboConfigs: [
        for (final raw in asList(json['combo_packages_config']))
          AdminComboConfig(
            packageTypeId: asInt(asMap(raw)['package_type_id']),
            foodTypeIds: [
              for (final id in asList(asMap(raw)['food_type_ids'])) asInt(id),
            ],
            monthlyCoins: asInt(asMap(raw)['monthly_coins']),
            validityDays: asIntOrNull(asMap(raw)['validity_days']),
            isCarryForward: asBool(asMap(raw)['is_carry_forward']),
            carryForwardPoints: asInt(asMap(raw)['carry_forward_points']),
            isExtendable: asBool(asMap(raw)['is_extendable']),
            extendedDays: asInt(asMap(raw)['extended_days']),
            isActive: asBool(asMap(raw)['is_active']),
          ),
      ],
    );
  }
}
