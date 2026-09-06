// import 'dart:convert';

// import 'package:http/http.dart' as http;
// import 'package:mess_demo_apk1/core/auth/local_auth.dart';
// import 'package:mess_demo_apk1/core/network/api_config.dart';
// import 'package:mess_demo_apk1/features/customer_search/data/foodResponseOut.dart';
// import 'package:mess_demo_apk1/features/customer_search/data/search_mess_api_request.dart';

// class FlexiblePackageRequestApiService {
//   // Constructor
//   const FlexiblePackageRequestApiService();

//   Future<SearchMessResponse> searchMess(
//     SearchMessServiceRequest request,
//   ) async {
//     // Get access token
//     final token = AuthSession.instance.accessToken;

//     if (token == null) {
//       throw Exception("Please login again");
//     }

//     final response = await http.post(
//       ApiConfig.uri(
//         '/flexible_package_request/mess/{mess_id}/flexible_request',
//       ),
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//       body: jsonEncode(request.toJson()),
//     );

//     if (response.statusCode == 200) {
//       return SearchMessResponse.fromJson(jsonDecode(response.body));
//     }

//     if (response.statusCode == 401 || response.statusCode == 403) {
//       throw Exception("Your session has expired. Please login again.");
//     }

//     throw Exception(_errorMessage(response));
//   }

//   String _errorMessage(http.Response response) {
//     try {
//       final body = jsonDecode(response.body);

//       final detail = body is Map<String, dynamic> ? body['detail'] : null;

//       if (detail is String && detail.trim().isNotEmpty) {
//         return detail;
//       }
//     } catch (_) {
//       // If backend does not return JSON, show a stable user-facing message.
//     }

//     return 'Could not search your details. Please try again later.';
//   }
// }

import 'dart:convert';

import 'package:http/http.dart' as http show post, Response;
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/network/api_config.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_response.dart';

class FlexiblePackageRequestApiService {
  const FlexiblePackageRequestApiService();

  Future<PackageRequestResponse> createRequest(
    int messId,
    FlexiblePackageRequest request,
  ) async {
    final token = AuthSession.instance.accessToken;
    if (token == null) throw Exception("Please login again");

    final response = await http.post(
      ApiConfig.uri('/flexible_package_request/mess/$messId/flexible_request'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      return PackageRequestResponse.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception("Your session has expired. Please login again.");
    }
    throw Exception(_errorMessage(response));
  }

  String _errorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      final detail = body is Map<String, dynamic> ? body['detail'] : null;
      if (detail is String && detail.trim().isNotEmpty) return detail;
    } catch (_) {}
    return 'Could not submit your request. Please try again later.';
  }
}
