import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The five tabs of the owner bottom bar, in bar order.
enum OwnerTab { home, members, requests, messQr, settings }

/// The selected tab of the owner shell. Screens inside the owner app set it to move to a
/// tab (instead of pushing a second copy of that screen).
final ownerTabProvider = StateProvider<OwnerTab>((ref) => OwnerTab.home);
