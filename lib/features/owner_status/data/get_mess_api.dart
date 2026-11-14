import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/customer_search/data/MessOut.dart';

class MessDetails {
  // Constructor
  const MessDetails();

  Future<MessOut> getMessDetails() async {
    final response = await ApiClient.instance.get('/mess/my-mess');

    if (response.statusCode == 200) {
      return MessOut.fromJson(jsonDecode(response.body));
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not search your details. Please try again later.',
    );
  }
}
