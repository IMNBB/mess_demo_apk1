import 'package:mess_demo_apk1/features/customer_search/data/foodService.dart';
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
  });

  final int messId;
  final String messName;
  final String messAddress;
  final String messDescription;
  final String messPhone;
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

  final bool isVerified;

  factory MessOut.fromJson(Map<String, dynamic> json) {
    return MessOut(
      messId: json['mess_id'] as int,
      messName: json['mess_name'] as String,
      messAddress: json['mess_address'] as String,
      messDescription: json['mess_description'] as String,
      messPhone: json['mess_phone'] as String,
      messCity: json['mess_city'] as String,
      messPincode: json['mess_pincode'] as int,

      foodServices: (json['food_services'] as List<dynamic>)
          .map((e) => FoodService.fromJson(e as Map<String, dynamic>))
          .toList(),

      foodServiceTypes: (json['food_service_types'] as List<dynamic>)
          .map((e) => FoodServiceType.fromJson(e as Map<String, dynamic>))
          .toList(),

      foodVegNonVegTypes:
          (json['food_veg_non_veg_types'] as List<dynamic>)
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

      monthlyPackagesConfig:
          (json['monthly_packages_config'] as List<dynamic>)
              .map((e) => MonthlyPackage.fromJson(e as Map<String, dynamic>))
              .toList(),

      flexiblePackagesConfig: json['flexible_packages_config'],

      isVerified: json['is_verified'] as bool,
    );
  }
}