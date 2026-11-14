import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_form_request.dart';

class CustomerFormApiService {
  const CustomerFormApiService();

  Future<void> submit(CustomerFormRequest request) async {
    final response = await ApiClient.instance.post(
      '/customer/customer_form',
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
}
