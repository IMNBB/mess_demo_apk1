import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';

/// The owner edit calls: `PATCH /messes/me/basic` and the four `PUT /messes/me/*` paths.
/// Every call answers 200 with the updated mess; the screen reloads it with
/// `GET /messes/me`, so the body is not parsed here.
class EditMessApiService {
  const EditMessApiService();

  static const _fallback = 'Could not save your changes. Please try again.';

  Future<void> saveBasic(Map<String, dynamic> changedFields) async {
    final response = await ApiClient.instance.patch(
      '/messes/me/basic',
      body: changedFields,
    );
    _check(response);
  }

  Future<void> saveTimings(List<Map<String, dynamic>> timings) {
    return _put('/messes/me/service-timings', {'timings': timings});
  }

  Future<void> saveOffDays(List<Map<String, dynamic>> offDays) {
    return _put('/messes/me/off-days', {'off_days': offDays});
  }

  /// [comboConfigs] (combo packages) is always the FULL list when the app sends it: the
  /// server keeps the stored combos only when the key is left out.
  Future<void> saveMonthlyConfigs(
    List<Map<String, dynamic>> configs, {
    List<Map<String, dynamic>>? comboConfigs,
  }) {
    return _put('/messes/me/monthly-configs', {
      'monthly_configs': configs,
      if (comboConfigs != null) 'combo_configs': comboConfigs,
    });
  }

  /// [serviceTypeIds] is the full list of kinds the mess offers: 0 = Veg, 1 = Non-veg.
  /// The server answers 409 with a message when a removed kind is still in use.
  Future<void> saveServiceTypes(List<int> serviceTypeIds) {
    return _put('/messes/me/service-types', {'service_type_ids': serviceTypeIds});
  }

  Future<void> saveFlexibleConfigs(List<Map<String, dynamic>> configs) {
    return _put('/messes/me/flexible-configs', {'flexible_configs': configs});
  }

  Future<void> _put(String path, Map<String, dynamic> body) async {
    final response = await ApiClient.instance.put(path, body: body);
    _check(response);
  }

  void _check(http.Response response) {
    if (response.statusCode == 200) {
      return;
    }
    throw ApiException.fromResponse(response, fallback: _fallback);
  }
}
