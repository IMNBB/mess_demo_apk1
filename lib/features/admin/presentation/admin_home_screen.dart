import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/admin_strings.dart';
import 'package:mess_demo_apk1/features/admin/presentation/dashboard_tab.dart';
import 'package:mess_demo_apk1/features/admin/presentation/messes_tab.dart';
import 'package:mess_demo_apk1/features/auth/presentation/sign_out_action.dart';

/// Home of an admin account: bottom navigation with Dashboard, Messes, Users and
/// Activity. The tabs keep their state while the admin switches between them.
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  static const int _dashboardTab = 0;
  static const int _messesTab = 1;
  static const int _activityTab = 3;

  int _index = 0;

  /// Status chip of the Messes tab: `pending` (default), `verified`, `rejected`, `all`.
  final ValueNotifier<String> _messFilter = ValueNotifier<String>(
    MessesTab.filterPending,
  );

  /// Bumped when the admin returns to the Dashboard tab so its counts reload.
  final ValueNotifier<int> _dashboardRefresh = ValueNotifier<int>(0);

  @override
  void dispose() {
    _messFilter.dispose();
    _dashboardRefresh.dispose();
    super.dispose();
  }

  void _selectTab(int value) {
    if (value == _dashboardTab && _index != _dashboardTab) {
      _dashboardRefresh.value++;
    }
    setState(() => _index = value);
  }

  void _openMesses(String filter) {
    _messFilter.value = filter;
    setState(() => _index = _messesTab);
  }

  void _openActivity() => setState(() => _index = _activityTab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AdminStrings.title),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: AdminStrings.signOut,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => signOutAndExit(context),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          DashboardTab(
            onOpenMesses: _openMesses,
            onOpenActivity: _openActivity,
            refresh: _dashboardRefresh,
          ),
          MessesTab(filter: _messFilter),
          const _ComingNextTab(
            icon: Icons.people_alt_outlined,
            text: AdminStrings.usersComingNext,
          ),
          const _ComingNextTab(
            icon: Icons.receipt_long_outlined,
            text: AdminStrings.activityComingNext,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: AdminStrings.tabDashboard,
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: AdminStrings.tabMesses,
          ),
          NavigationDestination(
            icon: Icon(Icons.people_alt_outlined),
            selectedIcon: Icon(Icons.people_alt_rounded),
            label: AdminStrings.tabUsers,
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: AdminStrings.tabActivity,
          ),
        ],
      ),
    );
  }
}

/// Placeholder for the tabs that are built in a later milestone.
class _ComingNextTab extends StatelessWidget {
  const _ComingNextTab({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 14),
            const Text(
              AdminStrings.comingNext,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
