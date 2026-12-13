import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';

/// The answer of a successful `POST /qr/scan`.
class ScanResult {
  const ScanResult({
    required this.messName,
    required this.mealName,
    required this.coinsLeft,
    this.daysLeft,
    this.walletKind,
    this.walletId,
  });

  final String messName;
  final String mealName;
  final int coinsLeft;

  /// Inclusive of today; null when the wallet has no end date yet.
  final int? daysLeft;
  final RequestKind? walletKind;
  final String? walletId;

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    final kind = json['wallet_type'];
    return ScanResult(
      messName: json['mess_name'] as String? ?? '',
      mealName: json['meal_name'] as String? ?? '',
      coinsLeft: (json['coins_left'] as num?)?.toInt() ?? 0,
      daysLeft: (json['days_left'] as num?)?.toInt(),
      walletKind: kind == 'monthly'
          ? RequestKind.monthly
          : kind == 'flexible'
          ? RequestKind.flexible
          : null,
      walletId: json['wallet_id'] as String?,
    );
  }
}

/// One entry of the 409 `choices` list: a wallet that can be used now.
class ScanChoice {
  const ScanChoice({
    required this.kind,
    required this.walletId,
    required this.mealName,
    required this.serviceName,
    this.foodTypeId,
  });

  final RequestKind kind;
  final String walletId;
  final String mealName;
  final String serviceName;

  /// The meal this choice stands for (`food_type_id`). The server sends it for every
  /// choice; it MUST go back with the wallet (a combo wallet covers several meals).
  final int? foodTypeId;

  /// `monthly` or `flexible`, as the server wants it back.
  String get kindCode => kind == RequestKind.monthly ? 'monthly' : 'flexible';

  static ScanChoice? tryParse(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final kind = json['wallet_kind'];
    final id = json['wallet_id'];
    if (id is! String || (kind != 'monthly' && kind != 'flexible')) return null;
    return ScanChoice(
      kind: kind == 'monthly' ? RequestKind.monthly : RequestKind.flexible,
      walletId: id,
      mealName: json['meal_name'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      foodTypeId: json['food_type_id'] is num
          ? (json['food_type_id'] as num).toInt()
          : null,
    );
  }
}

/// The 409 "more than one wallet can be used now" answer: nothing was spent, the app
/// asks which one and scans again with the same text.
class ScanChoiceRequired extends ApiException {
  const ScanChoiceRequired(super.message, this.choices)
    : super(statusCode: 409);

  final List<ScanChoice> choices;
}

/// `POST /qr/scan` (customer token).
class ScanApiService {
  const ScanApiService();

  /// [qrText] is the scanned text as it is (the server accepts the bare token or the
  /// `messwala://scan?token=...` text). [choice] is sent only after a 409 choice.
  /// Throws [ScanChoiceRequired] for a 409 with choices and [ApiException] (server
  /// message) for every other refusal.
  Future<ScanResult> scan(String qrText, {ScanChoice? choice}) async {
    final response = await ApiClient.instance.post(
      '/qr/scan',
      body: {
        'qr_token': qrText,
        if (choice != null) 'wallet_kind': choice.kindCode,
        if (choice != null) 'wallet_id': choice.walletId,
        if (choice?.foodTypeId case final mealId?) 'food_type_id': mealId,
      },
    );

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          return ScanResult.fromJson(decoded);
        }
      } catch (_) {
        // Unreadable answer: falls through to the ApiException below.
      }
    }

    if (response.statusCode == 409) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic> && decoded['choices'] is List) {
          final choices = <ScanChoice>[
            for (final item in decoded['choices'] as List)
              if (ScanChoice.tryParse(item) case final parsed?) parsed,
          ];
          if (choices.isNotEmpty) {
            final message = decoded['message'];
            throw ScanChoiceRequired(message is String ? message : '', choices);
          }
        }
      } on ScanChoiceRequired {
        rethrow;
      } catch (_) {
        // Not the choice body: handled as a normal 409 refusal below.
      }
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not scan the QR code. Please try again.',
    );
  }
}
