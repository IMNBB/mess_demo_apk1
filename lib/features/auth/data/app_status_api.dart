import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/auth/data/app_status_response.dart';

class AppStatusApiService {
  const AppStatusApiService();

  Future<AppStatusResponse> fetch() async {
    final response = await ApiClient.instance.get('/auth/app-status');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return AppStatusResponse.fromJson(decoded as Map<String, dynamic>);
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not load your account status. Please try again.',
    );
  }
}
