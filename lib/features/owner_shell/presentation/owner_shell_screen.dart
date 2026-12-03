import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/request_screen.dart';
import 'package:mess_demo_apk1/features/members/presentaion/mess_members.dart';
import 'package:mess_demo_apk1/features/members/provider/member_provider.dart';
import 'package:mess_demo_apk1/features/owner_qr/presentation/owner_qr_screen.dart';
import 'package:mess_demo_apk1/features/owner_shell/presentation/owner_settings_tab.dart';
import 'package:mess_demo_apk1/features/owner_shell/provider/owner_tab_provider.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/screens/owner_dashboard_screen.dart';

/// The owner app for a verified mess: one Scaffold with the five-tab bottom bar (Home,
/// Members, Requests, Mess QR, Settings). Tab bodies are built the first time they are
/// opened and then kept alive (IndexedStack). There is no floating button: owners do not
/// scan.
class OwnerShellScreen extends ConsumerStatefulWidget {
  const OwnerShellScreen({super.key});

  @override
  ConsumerState<OwnerShellScreen> createState() => _OwnerShellScreenState();
}

class _OwnerShellScreenState extends ConsumerState<OwnerShellScreen> {
  // Tabs opened at least once (only those are built).
  final Set<int> _visited = {OwnerTab.home.index};

  // A new shell always opens on Home, even when an older shell left another tab
  // selected; until the reset ran, Home is shown.
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(ownerTabProvider.notifier).state = OwnerTab.home;
      setState(() => _ready = true);
    });
  }

  Widget _tabBody(OwnerTab tab) {
    return switch (tab) {
      OwnerTab.home => const OwnerDashboardScreen(),
      OwnerTab.members => const MembersScreen(embedded: true),
      OwnerTab.requests => const PackageTypeSelector(embedded: true),
      OwnerTab.messQr => const OwnerQrScreen(embedded: true),
      OwnerTab.settings => const OwnerSettingsTab(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final tab = _ready ? ref.watch(ownerTabProvider) : OwnerTab.home;
    _visited.add(tab.index);

    // Requests decided on the Requests tab change the members: the Members tab loads
    // again each time it is opened.
    ref.listen<OwnerTab>(ownerTabProvider, (previous, next) {
      if (next == OwnerTab.members && previous != OwnerTab.members) {
        ref.invalidate(membersFutureProvider);
      }
    });

    final labels = <OwnerTab, String>{
      OwnerTab.home: l.text('ownerNav.home'),
      OwnerTab.members: l.text('ownerNav.members'),
      OwnerTab.requests: l.text('ownerNav.requests'),
      OwnerTab.messQr: l.text('ownerNav.messQr'),
      OwnerTab.settings: l.text('ownerNav.settings'),
    };
    const icons = <OwnerTab, (IconData, IconData)>{
      OwnerTab.home: (Icons.home_outlined, Icons.home_rounded),
      OwnerTab.members: (Icons.people_alt_outlined, Icons.people_alt_rounded),
      OwnerTab.requests: (
        Icons.person_add_alt_1_outlined,
        Icons.person_add_alt_1_rounded,
      ),
      OwnerTab.messQr: (Icons.qr_code_2_rounded, Icons.qr_code_2_rounded),
      OwnerTab.settings: (Icons.settings_outlined, Icons.settings_rounded),
    };

    return PopScope(
      // Back on another tab goes to Home first; on Home it leaves the app as before.
      canPop: tab == OwnerTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          ref.read(ownerTabProvider.notifier).state = OwnerTab.home;
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: tab.index,
          children: [
            for (final item in OwnerTab.values)
              _visited.contains(item.index)
                  ? _tabBody(item)
                  : const SizedBox.shrink(),
          ],
        ),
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
            onDestinationSelected: (index) =>
                ref.read(ownerTabProvider.notifier).state =
                    OwnerTab.values[index],
            destinations: [
              for (final item in OwnerTab.values)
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
