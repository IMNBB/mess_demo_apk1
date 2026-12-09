//write the cklass to call the api

import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/members/flexible/data/flexible_members_out.dart';

class MessFlexibleMembers {
  const MessFlexibleMembers();

  Future<List<MessFlexibleMemberOut>> getMessMember({int? foodTypeId}) async {
    final response = await ApiClient.instance.get(
      foodTypeId == null
          ? '/accept_flexible_members/flexible_members'
          : '/accept_flexible_members/flexible_members?food_type_id=$foodTypeId',
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => MessFlexibleMemberOut.fromJson(e)).toList();
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not search your details. Please try again later.',
    );
  }
}
