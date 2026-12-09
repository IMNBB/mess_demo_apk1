import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';
import 'package:mess_demo_apk1/features/customer_search/data/flexible_package.dart';
import 'package:mess_demo_apk1/features/customer_search/data/form_schedule.dart';
import 'package:mess_demo_apk1/features/customer_search/data/monthly_package.dart';
import 'package:mess_demo_apk1/features/customer_search/data/service_timing.dart';

/// One `{<id key>, name}` entry of the current `GET /messes/me` answer
/// (food types, services offered, veg/non-veg types and package types).
class OwnerMessNamedItem {
  const OwnerMessNamedItem({required this.id, required this.name});

  final int id;
  final String name;

  factory OwnerMessNamedItem.fromJson(Map<String, dynamic> json, String idKey) {
    return OwnerMessNamedItem(
      id: json[idKey] as int,
      name: json['name'] as String,
    );
  }
}

/// The owner's own mess, parsed from the CURRENT `MessOut` of `GET /messes/me`
/// (keys `name`, `address`, `food_types`, `timings`, `off_days`, `monthly_configs`...).
/// The search result model (`customer_search/data/messOut.dart`) keeps the legacy keys.
class OwnerMessOut {
  const OwnerMessOut({
    required this.messId,
    required this.name,
    required this.address,
    required this.description,
    required this.phone,
    required this.city,
    required this.pincode,
    required this.foodTypes,
    required this.servicesOffered,
    required this.serviceTypes,
    required this.timings,
    required this.offDays,
    required this.packageTypes,
    required this.monthlyConfigs,
    required this.flexibleConfigs,
    required this.isVerified,
    this.comboConfigs = const [],
  });

  final int messId;
  final String name;
  final String address;
  final String description;
  final String? phone;
  final String city;
  final int pincode;

  final List<OwnerMessNamedItem> foodTypes;
  final List<OwnerMessNamedItem> servicesOffered;
  final List<OwnerMessNamedItem> serviceTypes;
  final List<ServiceTiming> timings;
  final List<FoodSchedule> offDays;
  final List<OwnerMessNamedItem> packageTypes;
  final List<MonthlyPackage> monthlyConfigs;
  final List<FlexiblePackageConfigOut> flexibleConfigs;

  /// Combo packages (`combo_configs`): every combo of the mess, active or not.
  final List<ComboPackage> comboConfigs;

  final bool isVerified;

  static List<T> _list<T>(Object? value, T Function(Map<String, dynamic>) map) {
    if (value is! List) {
      return <T>[];
    }
    return value.whereType<Map<String, dynamic>>().map(map).toList();
  }

  factory OwnerMessOut.fromJson(Map<String, dynamic> json) {
    return OwnerMessOut(
      messId: json['mess_id'] as int,
      name: json['name'] as String,
      address: json['address'] as String,
      description: json['description'] as String,
      phone: json['phone'] as String?,
      city: json['city'] as String,
      pincode: json['pincode'] as int,
      foodTypes: _list(
        json['food_types'],
        (e) => OwnerMessNamedItem.fromJson(e, 'food_type_id'),
      ),
      servicesOffered: _list(
        json['services_offered'],
        (e) => OwnerMessNamedItem.fromJson(e, 'service_offered_id'),
      ),
      serviceTypes: _list(
        json['service_types'],
        (e) => OwnerMessNamedItem.fromJson(e, 'service_type_id'),
      ),
      timings: _list(json['timings'], ServiceTiming.fromJson),
      offDays: _list(json['off_days'], FoodSchedule.fromJson),
      packageTypes: _list(
        json['package_types'],
        (e) => OwnerMessNamedItem.fromJson(e, 'package_type_id'),
      ),
      monthlyConfigs: _list(json['monthly_configs'], MonthlyPackage.fromJson),
      flexibleConfigs: _list(
        json['flexible_configs'],
        FlexiblePackageConfigOut.fromJson,
      ),
      comboConfigs: ComboPackage.listFrom(json['combo_configs']),
      isVerified: json['is_verified'] as bool,
    );
  }
}
