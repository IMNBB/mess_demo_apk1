import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/menu/data/menu_api.dart';
import 'package:mess_demo_apk1/features/menu/data/menu_models.dart';
import 'package:mess_demo_apk1/features/wallets/provider/my_wallets_provider.dart';

final menuApiProvider = Provider<MenuApiService>((ref) => const MenuApiService());

/// The owner's whole menu (`GET /messes/me/menu`). Invalidated after every save or
/// removal so the week and the 7 dates always show what the server stored.
final ownerMenuProvider = FutureProvider.autoDispose<OwnerMenu>(
  (ref) => ref.read(menuApiProvider).ownerMenu(),
);

/// Today's menu of the customer's live wallets (`GET /customers/menu/today`).
final memberTodayMenuProvider =
    FutureProvider.autoDispose<List<MemberTodayMenu>>(
      (ref) => ref.read(menuApiProvider).todayMenu(),
    );

/// The 7 days from today for one wallet; null when the server answers 404 (the wallet
/// is not live).
final walletMenuProvider = FutureProvider.autoDispose
    .family<MemberWalletMenu?, WalletKey>(
      (ref, key) => ref.read(menuApiProvider).walletMenu(key.$1, key.$2),
    );
