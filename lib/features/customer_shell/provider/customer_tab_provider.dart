import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The five tabs of the customer bottom bar, in bar order.
enum CustomerTab { home, wallets, myMess, search, settings }

/// The selected tab of the customer shell. Screens inside the customer app set it to
/// move to a tab (instead of pushing a second copy of that screen).
final customerTabProvider = StateProvider<CustomerTab>(
  (ref) => CustomerTab.home,
);
