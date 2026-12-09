import 'package:mess_demo_apk1/features/customer_requests/provider/my_requests_provider.dart';

/// A meal the customer cannot request again: the server allows one active or pending
/// request per customer and meal, across all messes.
class BlockedMeal {
  const BlockedMeal({required this.isActive, this.messName});

  /// true = an active membership, false = a live pending request.
  final bool isActive;
  final String? messName;
}

/// The blocked meals (food type id -> why) from data the app already loaded for the
/// home: the memberships of app-status and the live pending requests of the two lists.
/// An active membership wins over a pending request. The server stays the final check.
Map<int, BlockedMeal> blockedMealsOf(CustomerHomeData data) {
  final blocked = <int, BlockedMeal>{};
  for (final membership in data.memberships) {
    // A combo wallet takes every one of its meals (one live request or wallet per meal).
    final mealIds = membership.meals.ids.isNotEmpty
        ? membership.meals.ids
        : [if (membership.foodTypeId != null) membership.foodTypeId!];
    for (final foodTypeId in mealIds) {
      blocked[foodTypeId] = BlockedMeal(
        isActive: true,
        messName: membership.messName,
      );
    }
  }
  final now = DateTime.now();
  for (final request in data.pending) {
    if (!request.expiresAt.isAfter(now)) continue;
    final mealIds = request.meals.ids.isNotEmpty
        ? request.meals.ids
        : [request.foodTypeId];
    for (final foodTypeId in mealIds) {
      blocked.putIfAbsent(
        foodTypeId,
        () => BlockedMeal(isActive: false, messName: request.messName),
      );
    }
  }
  return blocked;
}
