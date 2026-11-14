import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/add_mess/data/add_mess_form_request.dart';

class AddMessFormApiService {
  const AddMessFormApiService();

  Future<void> submit(AddMessFormRequest request) async {
    final response = await ApiClient.instance.post(
      '/mess/add_mess',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your mess. Please try again.',
    );
  }

  Future<void> saveBasic(AddMessBasicDraftRequest request) async {
    final response = await ApiClient.instance.patch(
      '/mess/draft/basic',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your mess. Please try again.',
    );
  }

  Future<void> saveServiceOptions(
    AddMessServiceOptionsDraftRequest request,
  ) async {
    final response = await ApiClient.instance.patch(
      '/mess/draft/services',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your mess. Please try again.',
    );
  }

  Future<void> saveTimings(AddMessTimingsDraftRequest request) async {
    final response = await ApiClient.instance.patch(
      '/mess/draft/timings',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your mess. Please try again.',
    );
  }

  Future<void> savePackages(AddMessPackagesDraftRequest request) async {
    final response = await ApiClient.instance.patch(
      '/mess/draft/packages',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your mess. Please try again.',
    );
  }

  Future<void> submitDraftForReview() async {
    final response = await ApiClient.instance.post('/mess/draft/submit');

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your mess. Please try again.',
    );
  }
}
