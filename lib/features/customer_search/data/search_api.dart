import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/customer_search/data/foodResponseOut.dart';
import 'package:mess_demo_apk1/features/customer_search/data/search_mess_api_request.dart';

class SearchMessApiService {
  // Constructor
  const SearchMessApiService();

  Future<SearchMessResponse> searchMess(
    SearchMessServiceRequest request,
  ) async {
    final response = await ApiClient.instance.post(
      // Paging is a QUERY parameter on the backend (`page`, `per_page`, default 10), not a
      // body key.
      '/search/search_mess?page=${request.page}',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return SearchMessResponse.fromJson(jsonDecode(response.body));
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not search your details. Please try again later.',
    );
  }
}
