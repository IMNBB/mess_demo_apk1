import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_request.dart';

final monthlyPackageRequestProvider = Provider<MonthlyPackageRequest>((ref) {
  return const MonthlyPackageRequest(
    foodTypeId: [],
    serviceTypeId: [],
    serviceOfferedId: [],
    packageTypeId: 0,
  );
});

final flexiblePackageRequestProvider = Provider<FlexiblePackageRequest>((ref) {
  return const FlexiblePackageRequest(
    foodTypeId: [],
    serviceTypeId: [],
    serviceOfferedId: [],
    packageTypeId: 0,
    noOfDaysRequested: 0,
    noOfCoinsRequested: 0,
  );
});

class requestData {
  const requestData({required this.monthly, required this.flexible});
  final MonthlyPackageRequest monthly;
  final FlexiblePackageRequest flexible;
}

final packagRequestProvider = Provider<requestData>((ref) {
  final monthly = ref.read(monthlyPackageRequestProvider);
  final flexible = ref.read(flexiblePackageRequestProvider);

  return requestData(monthly: monthly, flexible: flexible);
});
