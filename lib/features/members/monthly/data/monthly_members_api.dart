//write the cklass to call the api

import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/members/monthly/data/monthly_members_out.dart';

class MonthlyMessMembers {
  const MonthlyMessMembers();

  Future<List<MessMemberOut>> getMessMember({int? foodTypeId}) async {
    final response = await ApiClient.instance.get(
      foodTypeId == null
          ? '/accept_monthly_members/monthly_members'
          : '/accept_monthly_members/monthly_members?food_type_id=$foodTypeId',
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => MessMemberOut.fromJson(e)).toList();
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not search your details. Please try again later.',
    );
  }
}
