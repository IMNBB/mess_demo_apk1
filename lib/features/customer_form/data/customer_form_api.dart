import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_form_request.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_profile.dart';

class CustomerFormApiService {
  const CustomerFormApiService();

  /// `GET /customers/profile`. Null when there is no profile yet (404).
  Future<CustomerProfile?> fetch() async {
    final response = await ApiClient.instance.get('/customers/profile');

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          return CustomerProfile.fromJson(decoded);
        }
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }
    if (response.statusCode == 404) {
      return null;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not load your profile. Please try again.',
    );
  }

  /// `POST /customers/profile`: creates the profile.
  Future<void> submit(CustomerFormRequest request) async {
    final response = await ApiClient.instance.post(
      '/customers/profile',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not save your details. Please try again.',
    );
  }

  /// `PATCH /customers/profile` with only the changed fields (never a null).
  Future<void> update(Map<String, dynamic> changedFields) async {
    final response = await ApiClient.instance.patch(
      '/customers/profile',
      body: changedFields,
    );

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not save your details. Please try again.',
    );
  }
}
