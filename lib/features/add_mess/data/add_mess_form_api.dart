import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/add_mess/data/add_mess_form_request.dart';
import 'package:mess_demo_apk1/features/add_mess/data/get_add_mess_save_data.dart';

class AddMessFormApiService {
  const AddMessFormApiService();

  static const _saveFallback = 'Could not save your mess details. Please try again.';

  Future<AddMessDraft> getDraft() async {
    final response = await ApiClient.instance.get('/messes/drafts');
    if (response.statusCode == 200) {
      final decoded = _decode(response);
      if (decoded != null) {
        return AddMessDraft.fromJson(decoded);
      }
    }
    throw ApiException.fromResponse(
      response,
      fallback: 'Could not load your saved draft. Please try again.',
    );
  }

  Future<void> saveBasic(AddMessBasicDraftRequest request) {
    return _patchStep('/messes/drafts/basic', request.toJson());
  }

  Future<void> saveServiceOptions(AddMessServiceOptionsDraftRequest request) {
    return _patchStep('/messes/drafts/services', request.toJson());
  }

  Future<void> saveTimings(AddMessTimingsDraftRequest request) {
    return _patchStep('/messes/drafts/timings', request.toJson());
  }

  Future<void> savePackages(AddMessPackagesDraftRequest request) {
    return _patchStep('/messes/drafts/packages', request.toJson());
  }

  Future<AddMessSubmitResult> submitDraftForReview() async {
    final response = await ApiClient.instance.post('/messes/drafts/submit');

    if (response.statusCode == 200) {
      final decoded = _decode(response);
      if (decoded != null) {
        return AddMessSubmitResult.fromJson(decoded);
      }
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your mess. Please try again.',
    );
  }

  Future<void> _patchStep(String path, Map<String, dynamic> body) async {
    final response = await ApiClient.instance.patch(path, body: body);

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(response, fallback: _saveFallback);
  }

  Map<String, dynamic>? _decode(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Unreadable body: the caller raises an ApiException with the fallback text.
    }
    return null;
  }
}
