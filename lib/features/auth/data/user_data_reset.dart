import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/provider/search_provider.dart';
import 'package:mess_demo_apk1/features/members/provider/member_provider.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/future_provider.dart';

/// Forgets everything the app cached about the signed-in account. Call it whenever a
/// session ends (sign-out or expiry) so the next account never sees the previous one's
/// mess, members or search results. Providers that keep no account data (services, the
/// language, auto-disposed request lists) are left alone.
void resetUserData(ProviderContainer container) {
  container.invalidate(messDetailsFutureProvider);
  container.invalidate(membersFutureProvider);
  container.invalidate(searchNotifierProvider);
  container.invalidate(mastersProvider);
}
