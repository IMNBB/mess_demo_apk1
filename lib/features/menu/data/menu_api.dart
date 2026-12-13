import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/menu/data/menu_models.dart';

/// The owner menu calls (owner editor) and the member reads (home and wallet detail).
/// Contract: `docs/backend_v1.md` section 'Owner Menu'.
class MenuApiService {
  const MenuApiService();

  static const _loadFallback = 'Could not load the menu. Please try again.';
  static const _saveFallback = 'Could not save the menu. Please try again.';
  static const _removeFallback = 'Could not remove the change. Please try again.';

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _map(http.Response response, String fallback) {
    if (response.statusCode == 200) {
      final decoded = _decode(response);
      if (decoded is Map<String, dynamic>) return decoded;
    }
    throw ApiException.fromResponse(response, fallback: fallback);
  }

  static List<Map<String, dynamic>> _items(List<MenuItem> items) =>
      items.map((item) => item.toJson()).toList();

  // ------------------------------------------------------------------ owner

  /// `GET /messes/me/menu`: every offered meal with its week and the next 7 dates.
  Future<OwnerMenu> ownerMenu() async {
    final response = await ApiClient.instance.get('/messes/me/menu');
    final json = _map(response, _loadFallback);
    try {
      return OwnerMenu.fromJson(json);
    } catch (_) {
      throw ApiException.fromResponse(response, fallback: _loadFallback);
    }
  }

  /// `PUT /messes/me/menu/weekly/{food_type_id}/{weekday}`: replaces the whole slot
  /// (an empty list clears it).
  Future<void> saveWeekly(
    int foodTypeId,
    String weekday,
    List<MenuItem> items,
  ) async {
    final response = await ApiClient.instance.put(
      '/messes/me/menu/weekly/$foodTypeId/${Uri.encodeComponent(weekday)}',
      body: {'items': _items(items)},
    );
    _map(response, _saveFallback);
  }

  /// `PUT /messes/me/menu/days/{menu_date}/{food_type_id}`: the change for one date
  /// (today to today + 6; an empty list is allowed).
  Future<void> saveDayChange(
    String menuDate,
    int foodTypeId,
    List<MenuItem> items,
  ) async {
    final response = await ApiClient.instance.put(
      '/messes/me/menu/days/${Uri.encodeComponent(menuDate)}/$foodTypeId',
      body: {'items': _items(items)},
    );
    _map(response, _saveFallback);
  }

  /// `DELETE /messes/me/menu/days/{menu_date}/{food_type_id}`: back to the weekly plan.
  /// 204 on success; 404 `Day change not found` when there is none.
  Future<void> removeDayChange(String menuDate, int foodTypeId) async {
    final response = await ApiClient.instance.delete(
      '/messes/me/menu/days/${Uri.encodeComponent(menuDate)}/$foodTypeId',
    );
    if (response.statusCode == 204 || response.statusCode == 200) return;
    throw ApiException.fromResponse(response, fallback: _removeFallback);
  }

  // ------------------------------------------------------------------ member

  /// `GET /customers/menu/today`: one entry per (mess, meal) of the live wallets.
  Future<List<MemberTodayMenu>> todayMenu() async {
    final response = await ApiClient.instance.get('/customers/menu/today');
    if (response.statusCode == 200) {
      final decoded = _decode(response);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(MemberTodayMenu.fromJson)
            .toList();
      }
    }
    throw ApiException.fromResponse(response, fallback: _loadFallback);
  }

  /// `GET /customers/{monthly|flexible}-wallets/{wallet_id}/menu`: the 7 days from
  /// today. Null on 404 (`Wallet not found`: the wallet is not live, or not the
  /// caller's): the screen then shows no menu section.
  Future<MemberWalletMenu?> walletMenu(RequestKind kind, String walletId) async {
    final base = kind == RequestKind.monthly
        ? '/customers/monthly-wallets'
        : '/customers/flexible-wallets';
    final response = await ApiClient.instance.get('$base/$walletId/menu');
    if (response.statusCode == 404) return null;
    final json = _map(response, _loadFallback);
    try {
      return MemberWalletMenu.fromJson(json);
    } catch (_) {
      throw ApiException.fromResponse(response, fallback: _loadFallback);
    }
  }
}
