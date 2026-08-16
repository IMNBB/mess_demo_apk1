//write the cklass to call the api

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/network/api_config.dart';

import 'package:mess_demo_apk1/features/members/flexible/data/flexible_members_out.dart';

class MessFlexibleMembers {
  const MessFlexibleMembers();

  Future<List<MessFlexibleMemberOut>> getMessMember() async {
    final token = AuthSession.instance.accessToken;
    ;

    if (token == null) {
      throw Exception("Please login again");
    }

    final response = await http.get(
      ApiConfig.uri('/flexible_members/flexible_members'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => MessFlexibleMemberOut.fromJson(e)).toList();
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

      if (detail is String && detail.trim().isNotEmpty) {
        return detail;
      }
    } catch (_) {
      // If backend does not return JSON, show a stable user-facing message.
    }

    return 'Could not search your details. Please try again later.';
  }
}
