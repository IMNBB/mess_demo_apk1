import 'package:mess_demo_apk1/features/joining_request_mess.dart/RequestUserResponse.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_response.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_response.dart';

/// One owner request row (monthly or flexible) in one shape, for the grouped Requests card.
/// Only data already in the list row; [source] is the original response, kept so a person with
/// one request can still show the card the screen showed before grouping.
class OwnerRequestRow {
  const OwnerRequestRow({
    required this.monthly,
    required this.requestId,
    required this.customer,
    required this.user,
    required this.status,
    required this.expiresAt,
    required this.source,
    this.mealName,
    this.packageName,
    this.serviceLine,
  });

  factory OwnerRequestRow.monthly(MonthlyRequestOwnerResponse r) {
    return OwnerRequestRow(
      monthly: true,
      requestId: r.requestId,
      customer: r.customer,
      user: r.user,
      status: r.status,
      expiresAt: r.expiresAt,
      source: r,
      // A combo is ONE row: "Lunch + Dinner".
      mealName: r.meals.isCombo
          ? (r.meals.label ?? _join(r.foodTypes.map((e) => e.foodTypeName), ' + '))
          : _join(r.foodTypes.map((e) => e.foodTypeName)),
      packageName: r.packageType?.packageTypeName,
      serviceLine: _join([
        ...r.servicesOffered.map((e) => e.foodServiceTypeName),
        ...r.serviceTypes.map((e) => e.typeName),
      ], ' · '),
    );
  }

  factory OwnerRequestRow.flexible(FlexibleRequestOwnerResponse r) {
    return OwnerRequestRow(
      monthly: false,
      requestId: r.requestId,
      customer: r.customer,
      user: r.user,
      status: r.status,
      expiresAt: r.expiresAt,
      source: r,
      mealName: _join(r.foodTypes.map((e) => e.foodTypeName)),
      packageName: r.packageType?.packageTypeName,
      serviceLine: _join([
        ...r.servicesOffered.map((e) => e.foodServiceTypeName),
        ...r.serviceTypes.map((e) => e.typeName),
      ], ' · '),
    );
  }

  final bool monthly;
  final String requestId;
  final String customer;
  final RequestUserResponse? user;
  final String status;
  final DateTime expiresAt;
  final Object source;

  /// Null when the row has no readable meal name.
  final String? mealName;
  final String? packageName;
  final String? serviceLine;

  static String? _join(Iterable<String?> parts, [String separator = ', ']) {
    final text = parts
        .whereType<String>()
        .where((part) => part.trim().isNotEmpty)
        .join(separator);
    return text.isEmpty ? null : text;
  }
}
