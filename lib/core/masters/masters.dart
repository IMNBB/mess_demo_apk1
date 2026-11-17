import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';

/// One master row: `{id, name}`; package types also carry `code` (`monthly` / `flexible`,
/// null for any other id).
class MasterItem {
  const MasterItem({required this.id, required this.name, this.code});

  final int id;
  final String name;
  final String? code;

  factory MasterItem.fromJson(Map<String, dynamic> json) {
    return MasterItem(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String?,
    );
  }
}

/// The active master lists of `GET /masters`, ordered by id by the backend.
class Masters {
  const Masters({
    required this.foodTypes,
    required this.serviceTypes,
    required this.servicesOffered,
    required this.packageTypes,
  });

  /// Meals (breakfast, lunch, dinner).
  final List<MasterItem> foodTypes;

  /// Veg / non-veg (the request key is `service_type_id`).
  final List<MasterItem> serviceTypes;

  /// Dine-in / delivery (the request key is `service_offered_id`).
  final List<MasterItem> servicesOffered;

  /// Monthly / flexible.
  final List<MasterItem> packageTypes;

  factory Masters.fromJson(Map<String, dynamic> json) {
    List<MasterItem> list(String key) {
      final raw = json[key];
      if (raw is! List) {
        throw const FormatException('masters');
      }
      return raw
          .whereType<Map<String, dynamic>>()
          .map(MasterItem.fromJson)
          .toList();
    }

    return Masters(
      foodTypes: list('food_types'),
      serviceTypes: list('service_types'),
      servicesOffered: list('services_offered'),
      packageTypes: list('package_types'),
    );
  }

  static String? _nameOf(List<MasterItem> items, int id) {
    for (final item in items) {
      if (item.id == id) return item.name;
    }
    return null;
  }

  String? foodTypeName(int id) => _nameOf(foodTypes, id);
  String? serviceTypeName(int id) => _nameOf(serviceTypes, id);
  String? serviceOfferedName(int id) => _nameOf(servicesOffered, id);
  String? packageTypeName(int id) => _nameOf(packageTypes, id);

  /// Monthly and Flexible are found by the server `code`. Null when the list has no such row.
  int? get monthlyPackageId => _packageIdByCode('monthly');
  int? get flexiblePackageId => _packageIdByCode('flexible');

  int? _packageIdByCode(String code) {
    for (final item in packageTypes) {
      if (item.code == code) return item.id;
    }
    return null;
  }
}

class MastersApiService {
  const MastersApiService();

  Future<Masters> fetch() async {
    final response = await ApiClient.instance.get('/masters');

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          return Masters.fromJson(decoded);
        }
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not load the choices. Please try again.',
    );
  }
}

/// Loaded once and cached for the signed-in account. A failure is kept as an error state
/// until the user taps Retry (`ref.invalidate(mastersProvider)`). It is also invalidated on
/// sign-out/session expiry (see `resetUserData`) and loaded again after every sign-in.
final mastersProvider = FutureProvider<Masters>((ref) {
  return const MastersApiService().fetch();
});

/// Starts the load right after a sign-in or app start (a fresh fetch for this login).
void prefetchMasters(WidgetRef ref) {
  ref.invalidate(mastersProvider);
  ref.read(mastersProvider);
}

/// A clear error with a Retry button, shown wherever the master lists are needed but
/// could not be loaded (there is no fallback to built-in ids).
class MastersErrorView extends ConsumerWidget {
  const MastersErrorView({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations(ref.watch(selectedLanguageProvider));
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not load the choices: ${apiErrorText(error, localizations)}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.invalidate(mastersProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
