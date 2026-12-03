import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/customer_requests/presentation/my_requests_screen.dart';
import 'package:mess_demo_apk1/features/customer_requests/provider/my_requests_provider.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/search_mess.dart';
import 'package:mess_demo_apk1/features/customer_shell/presentation/customer_settings_tab.dart';
import 'package:mess_demo_apk1/features/customer_shell/provider/customer_tab_provider.dart';
import 'package:mess_demo_apk1/features/customer_status/presentation/screens/customer_dashboard_screen.dart';
import 'package:mess_demo_apk1/features/wallets/presentation/my_wallets_screen.dart';
import 'package:mess_demo_apk1/features/wallets/provider/my_wallets_provider.dart';

/// The customer app after the profile is complete: one Scaffold with the five-tab bottom
/// bar and the round Scan button floating above the centre of the bar. Tab bodies are
/// built the first time they are opened and then kept alive (IndexedStack), so switching
/// is instant and each tab keeps its scroll position.
class CustomerShellScreen extends ConsumerStatefulWidget {
  const CustomerShellScreen({super.key});

  @override
  ConsumerState<CustomerShellScreen> createState() =>
      _CustomerShellScreenState();
}

class _CustomerShellScreenState extends ConsumerState<CustomerShellScreen> {
  // Tabs opened at least once (only those are built).
  final Set<int> _visited = {CustomerTab.home.index};

  // A new shell always opens on Home, even when an older shell left another tab
  // selected; until the reset ran, Home is shown.
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(customerTabProvider.notifier).state = CustomerTab.home;
      setState(() => _ready = true);
    });
  }

  Future<void> _openScan() async {
    await Navigator.of(context).pushNamed(RouteConstants.scan);
    if (!mounted) return;
    // A scan changes the coins: the home and the wallets list load again.
    ref.invalidate(customerHomeProvider);
    ref.invalidate(myWalletsProvider);
  }

  Widget _tabBody(CustomerTab tab) {
    return switch (tab) {
      CustomerTab.home => const CustomerDashboardScreen(),
      CustomerTab.wallets => const MyWalletsScreen(embedded: true),
      CustomerTab.myMess => const MyRequestsScreen(embedded: true),
      CustomerTab.search => const JoinMessStartScreen(embedded: true),
      CustomerTab.settings => const CustomerSettingsTab(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final tab = _ready ? ref.watch(customerTabProvider) : CustomerTab.home;
    _visited.add(tab.index);

    // The Scan button needs at least one live (active) wallet; a blocked one cannot scan.
    final home = ref.watch(customerHomeProvider).valueOrNull;
    final hasActiveWallet =
        home?.memberships.any(
          (membership) => membership.walletStatus == 'active',
        ) ??
        false;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    final labels = <CustomerTab, String>{
      CustomerTab.home: l.text('nav.home'),
      CustomerTab.wallets: l.text('nav.wallets'),
      CustomerTab.myMess: l.text('nav.myMess'),
      CustomerTab.search: l.text('nav.search'),
      CustomerTab.settings: l.text('nav.settings'),
    };
    const icons = <CustomerTab, (IconData, IconData)>{
      CustomerTab.home: (Icons.home_outlined, Icons.home_rounded),
      CustomerTab.wallets: (
        Icons.account_balance_wallet_outlined,
        Icons.account_balance_wallet_rounded,
      ),
      CustomerTab.myMess: (Icons.restaurant_outlined, Icons.restaurant_rounded),
      CustomerTab.search: (Icons.search_rounded, Icons.search_rounded),
      CustomerTab.settings: (Icons.settings_outlined, Icons.settings_rounded),
    };

    return PopScope(
      // Back on another tab goes to Home first; on Home it leaves the app as before.
      canPop: tab == CustomerTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          ref.read(customerTabProvider.notifier).state = CustomerTab.home;
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: tab.index,
          children: [
            for (final item in CustomerTab.values)
              _visited.contains(item.index)
                  ? _tabBody(item)
                  : const SizedBox.shrink(),
          ],
        ),
        // centerFloat keeps the button in the body area just above the bar, so all five
        // tabs stay fully tappable. It is hidden while the keyboard is open.
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: hasActiveWallet && !keyboardOpen
            ? FloatingActionButton(
                heroTag: null,
                tooltip: l.text('scan.homeButton'),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: const CircleBorder(),
                onPressed: _openScan,
                child: const Icon(Icons.qr_code_scanner_rounded, size: 28),
              )
            : null,
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: AppColors.card,
            surfaceTintColor: Colors.transparent,
            indicatorColor: AppColors.primarySoft,
            iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
                color: states.contains(WidgetState.selected)
                    ? AppColors.primary
                    : AppColors.textMuted,
              ),
            ),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontSize: 12,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w800
                    : FontWeight.w600,
                color: states.contains(WidgetState.selected)
                    ? AppColors.primary
                    : AppColors.textMuted,
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: tab.index,
            onDestinationSelected: (index) => ref
                .read(customerTabProvider.notifier)
                .state = CustomerTab.values[index],
            destinations: [
              for (final item in CustomerTab.values)
                NavigationDestination(
                  icon: Icon(icons[item]!.$1),
                  selectedIcon: Icon(icons[item]!.$2),
                  label: labels[item]!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
