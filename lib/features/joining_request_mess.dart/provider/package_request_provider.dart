import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_request_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_response.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_request_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_response.dart';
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

// provider to call the get api request accept

final monthlyRequestsProvider = FutureProvider.autoDispose
    .family<List<MonthlyRequestOwnerResponse>, int>((ref, messId) async {
      return const MonthlyRequestOwnerApiService().getMonthlyRequests(messId);
    });

final flexibleRequestsProvider = FutureProvider.autoDispose
    .family<List<FlexibleRequestOwnerResponse>, int>((ref, messId) async {
      return const FlexibleRequestOwnerApiService().getFlexibleRequests(messId);
    });
