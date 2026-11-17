import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/admin_strings.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_api.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_dashboard.dart';
import 'package:mess_demo_apk1/features/admin/presentation/messes_tab.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_state_views.dart';

/// The admin dashboard: the 12 counts of `GET /admin/dashboard`, pull-to-refresh, and
/// taps on the mess and request tiles that open the matching list.
class DashboardTab extends StatefulWidget {
  const DashboardTab({
    required this.onOpenMesses,
    required this.onOpenActivity,
    this.refresh,
    super.key,
  });

  /// Fires when the admin comes back to this tab: the counts are reloaded (the tab is
  /// kept alive, so `initState` alone would leave them stale after a verify/reject).
  final Listenable? refresh;

  /// Opens the Messes tab on a status chip (`pending`, `verified`, `rejected`, `all`).
  final ValueChanged<String> onOpenMesses;

  /// Opens the Activity tab (requests).
  final VoidCallback onOpenActivity;

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  AdminDashboard? _dashboard;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.refresh?.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(DashboardTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refresh != widget.refresh) {
      oldWidget.refresh?.removeListener(_load);
      widget.refresh?.addListener(_load);
    }
  }

  @override
  void dispose() {
    widget.refresh?.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final dashboard = await const AdminDashboardApi().fetch();
      if (!mounted) return;
      setState(() {
        _dashboard = dashboard;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException
            ? error.message
            : AdminStrings.somethingWentWrong;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = _dashboard;

    if (dashboard == null) {
      if (_isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      return AdminErrorView(
        message: _error ?? AdminStrings.somethingWentWrong,
        onRetry: _load,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          _Section(
            title: AdminStrings.sectionMesses,
            tiles: [
              _Stat(
                label: AdminStrings.pendingMesses,
                value: dashboard.pendingMessVerifications,
                color: AppColors.amber,
                onTap: () => widget.onOpenMesses(MessesTab.filterPending),
              ),
              _Stat(
                label: AdminStrings.verifiedMesses,
                value: dashboard.verifiedMesses,
                color: AppColors.primary,
                onTap: () => widget.onOpenMesses(MessesTab.filterVerified),
              ),
              _Stat(
                label: AdminStrings.rejectedMesses,
                value: dashboard.rejectedMesses,
                color: AppColors.danger,
                onTap: () => widget.onOpenMesses(MessesTab.filterRejected),
              ),
              _Stat(
                label: AdminStrings.totalMesses,
                value: dashboard.totalMesses,
                color: AppColors.textPrimary,
                onTap: () => widget.onOpenMesses(MessesTab.filterAll),
              ),
            ],
          ),
          _Section(
            title: AdminStrings.sectionRequestsAndWallets,
            tiles: [
              _Stat(
                label: AdminStrings.pendingMonthlyRequests,
                value: dashboard.pendingMonthlyRequests,
                color: AppColors.amber,
                onTap: widget.onOpenActivity,
              ),
              _Stat(
                label: AdminStrings.pendingFlexibleRequests,
                value: dashboard.pendingFlexibleRequests,
                color: AppColors.amber,
                onTap: widget.onOpenActivity,
              ),
              _Stat(
                label: AdminStrings.activeMonthlyWallets,
                value: dashboard.activeMonthlyWallets,
                color: AppColors.primary,
              ),
              _Stat(
                label: AdminStrings.activeFlexibleWallets,
                value: dashboard.activeFlexibleWallets,
                color: AppColors.primary,
              ),
              _Stat(
                label: AdminStrings.expiredMonthlyWallets,
                value: dashboard.expiredMonthlyWallets,
                color: AppColors.textMuted,
              ),
              _Stat(
                label: AdminStrings.expiredFlexibleWallets,
                value: dashboard.expiredFlexibleWallets,
                color: AppColors.textMuted,
              ),
            ],
          ),
          _Section(
            title: AdminStrings.sectionPeople,
            tiles: [
              _Stat(
                label: AdminStrings.totalUsers,
                value: dashboard.totalUsers,
                color: AppColors.textPrimary,
              ),
              _Stat(
                label: AdminStrings.todayScans,
                value: dashboard.todayScans,
                color: AppColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat {
  const _Stat({
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final String label;
  final int value;
  final Color color;
  final VoidCallback? onTap;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.tiles});

  final String title;
  final List<_Stat> tiles;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final width = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final tile in tiles)
                    SizedBox(width: width, child: _StatTile(stat: tile)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: stat.onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${stat.value}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: stat.color,
                      ),
                    ),
                  ),
                  if (stat.onTap != null)
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                stat.label,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
