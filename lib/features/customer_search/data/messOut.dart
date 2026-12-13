import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';
import 'package:mess_demo_apk1/features/customer_search/data/flexible_package.dart';
import 'package:mess_demo_apk1/features/customer_search/data/food_service.dart';
import 'package:mess_demo_apk1/features/customer_search/data/food_service_type.dart';
import 'package:mess_demo_apk1/features/customer_search/data/food_veg_non_veg.dart';
import 'package:mess_demo_apk1/features/customer_search/data/form_schedule.dart';
import 'package:mess_demo_apk1/features/customer_search/data/monthly_package.dart';
import 'package:mess_demo_apk1/features/customer_search/data/package_type.dart';
import 'package:mess_demo_apk1/features/customer_search/data/service_timing.dart';

class MessOut {
  const MessOut({
    required this.messId,
    required this.messName,
    required this.messAddress,
    required this.messDescription,
    required this.messPhone,
    required this.messCity,
    required this.messPincode,
    required this.foodServices,
    required this.foodServiceTypes,
    required this.foodVegNonVegTypes,
    required this.serviceTimings,
    required this.foodTypeSchedules,
    required this.packageTypes,
    required this.monthlyPackagesConfig,
    required this.flexiblePackagesConfig,
    required this.isVerified,
    this.comboPackagesConfig = const [],
  });

  final String messId;
  final String messName;
  final String messAddress;
  final String messDescription;

  // Backend declares mess_phone as `str | None`, so this must be nullable.
  final String? messPhone;
  final String messCity;
  final int messPincode;

  final List<FoodService> foodServices;
  final List<FoodServiceType> foodServiceTypes;
  final List<VegNonVegType> foodVegNonVegTypes;
  final List<ServiceTiming> serviceTimings;
  final List<FoodSchedule> foodTypeSchedules;
  final List<PackageType> packageTypes;
  final List<MonthlyPackage> monthlyPackagesConfig;

  // We'll model this properly later if the backend starts returning data.
  final dynamic flexiblePackagesConfig;

  /// Combo packages of the mess (`combo_packages_config`); `monthlyPackagesConfig` lists
  /// the single-meal packages only.
  final List<ComboPackage> comboPackagesConfig;

  final bool isVerified;

  factory MessOut.fromJson(Map<String, dynamic> json) {
    return MessOut(
      messId: json['mess_id'] as String,
      messName: json['mess_name'] as String,
      messAddress: json['mess_address'] as String,
      messDescription: json['mess_description'] as String,
      messPhone: json['mess_phone'] as String?,
      messCity: json['mess_city'] as String,
      messPincode: json['mess_pincode'] as int,

      foodServices: (json['food_services'] as List<dynamic>)
          .map((e) => FoodService.fromJson(e as Map<String, dynamic>))
          .toList(),

      foodServiceTypes: (json['food_service_types'] as List<dynamic>)
          .map((e) => FoodServiceType.fromJson(e as Map<String, dynamic>))
          .toList(),

      foodVegNonVegTypes: (json['food_veg_non_veg_types'] as List<dynamic>)
          .map((e) => VegNonVegType.fromJson(e as Map<String, dynamic>))
          .toList(),

      serviceTimings: (json['service_timings'] as List<dynamic>)
          .map((e) => ServiceTiming.fromJson(e as Map<String, dynamic>))
          .toList(),

      foodTypeSchedules: (json['food_type_schedules'] as List<dynamic>)
          .map((e) => FoodSchedule.fromJson(e as Map<String, dynamic>))
          .toList(),

      packageTypes: (json['package_types'] as List<dynamic>)
          .map((e) => PackageType.fromJson(e as Map<String, dynamic>))
          .toList(),

      // monthly_packages_config is Optional on the backend, so guard against
      // null instead of blind-casting to List<dynamic>.
      monthlyPackagesConfig:
          (json['monthly_packages_config'] as List<dynamic>? ?? const [])
              .map((e) => MonthlyPackage.fromJson(e as Map<String, dynamic>))
              .toList(),

      // flexiblePackagesConfig: json['flexible_packages_config'],
      flexiblePackagesConfig:
          (json['flexible_packages_config'] as List<dynamic>? ?? const [])
              .map(
                (e) => FlexiblePackageConfigOut.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
      comboPackagesConfig: ComboPackage.listFrom(
        json['combo_packages_config'],
      ),
      isVerified: json['is_verified'] as bool,
    );
  }
}

/// Display helpers used by the search result card.
///
/// These were being called on MessOut (mess.name, mess.area, mess.foodText,
/// mess.packageText, mess.timingText) but never defined anywhere, which broke
/// compilation. They live here as an extension so MessOut stays a pure
/// transport model.
extension MessOutDisplay on MessOut {
  String get name => messName;

  String get area => messCity;

  /// e.g. "Veg, Non-Veg" — falls back to meal types, then a neutral label.
  String get foodText {
    if (foodVegNonVegTypes.isNotEmpty) {
      return foodVegNonVegTypes.map((e) => e.typeName).join(', ');
    }
    if (foodServices.isNotEmpty) {
      return foodServices.map((e) => e.foodTypeName).join(', ');
    }
    return 'Food type not listed';
  }

  /// e.g. "Monthly, Flexible"
  String get packageText {
    if (packageTypes.isEmpty) return 'No packages listed';
    return packageTypes.map((e) => e.packageName).join(', ');
  }

  /// e.g. "09:00–11:00" for the first configured slot, with a count suffix
  /// when the mess runs more than one.
  String get timingText {
    if (serviceTimings.isEmpty) return 'Timings not set';
    final first = serviceTimings.first;
    final base = '${_hhmm(first.startTime)}–${_hhmm(first.endTime)}';
    if (serviceTimings.length == 1) return base;
    return '$base +${serviceTimings.length - 1} more';
  }
}

/// Backend sends time as "HH:MM:SS"; trim the seconds for display.
String _hhmm(String raw) {
  final parts = raw.split(':');
  if (parts.length >= 2) return '${parts[0]}:${parts[1]}';
  return raw;
}
