import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/request_screen.dart';
import 'package:mess_demo_apk1/features/members/presentaion/mess_members.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/future_provider.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/screens/edit_mess_screen.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = AppPreferences.instance;

    final firstName =
        prefs.readString(
          key: AppPreferences.keyFirstName,
          defaultValue: 'Owner',
        ) ??
        'Owner';

    final messAsync = ref.watch(messDetailsFutureProvider);

    return messAsync.when(
      // =========================
      // LOADING
      // =========================
      loading: () {
        return const AppScaffold(
          showSignOut: true,
          child: Center(child: CircularProgressIndicator()),
        );
      },

      // =========================
      // ERROR
      // =========================
      error: (error, stackTrace) {
        return AppScaffold(
          showSignOut: true,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(error.toString(), textAlign: TextAlign.center),
            ),
          ),
        );
      },

      // =========================
      // DATA
      // =========================
      data: (mess) {
        return AppScaffold(
          showSignOut: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // =========================
                // HEADER
                // =========================
                _OwnerHeader(firstName: firstName, messName: mess.name),

                const SizedBox(height: 18),

                // =========================
                // MESS STATUS
                // =========================
                const _MessStatusCard(),

                const SizedBox(height: 18),

                // =========================
                // TODAY MEALS
                // =========================
                Text(
                  'Today meals',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),

                const SizedBox(height: 10),

                const _TodayMealCard(
                  icon: Icons.free_breakfast_rounded,
                  mealName: 'Breakfast',
                  memberCount: 18,
                  timeLabel: '8:00 AM - 10:00 AM',
                  statusLabel: 'Running',
                ),

                const _TodayMealCard(
                  icon: Icons.lunch_dining_rounded,
                  mealName: 'Lunch',
                  memberCount: 24,
                  timeLabel: '12:30 PM - 2:30 PM',
                  statusLabel: 'Next',
                ),

                const _TodayMealCard(
                  icon: Icons.dinner_dining_rounded,
                  mealName: 'Dinner',
                  memberCount: 20,
                  timeLabel: '8:00 PM - 10:00 PM',
                  statusLabel: 'Today',
                ),

                const SizedBox(height: 8),

                // =========================
                // PENDING REQUESTS
                // =========================
                _PendingRequestsCard(requestCount: 3, messId: mess.messId),

                const SizedBox(height: 18),

                // =========================
                // QUICK WORK
                // =========================
                Text(
                  'Quick work',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),

                const SizedBox(height: 10),

                _QuickActionGrid(messId: mess.messId),

                const SizedBox(height: 18),

                // =========================
                // SUPPORT
                // =========================
                const _SupportCard(),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// OWNER HEADER
// ============================================================

class _OwnerHeader extends StatelessWidget {
  const _OwnerHeader({required this.firstName, required this.messName});

  final String firstName;
  final String messName;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Namaste, $firstName',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                messName,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Settings',
          onPressed: () {},
          icon: const Icon(Icons.settings_rounded),
        ),
      ],
    );
  }
}

// ============================================================
// MESS STATUS CARD
// ============================================================

class _MessStatusCard extends StatefulWidget {
  const _MessStatusCard();

  @override
  State<_MessStatusCard> createState() => _MessStatusCardState();
}

class _MessStatusCardState extends State<_MessStatusCard> {
  bool _isMessOpen = true;

  @override
  Widget build(BuildContext context) {
    final statusColor = _isMessOpen ? AppColors.primary : AppColors.danger;

    final statusSoft = _isMessOpen
        ? AppColors.primarySoft
        : AppColors.dangerSoft;

    return _Panel(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: statusSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _isMessOpen
                  ? Icons.storefront_rounded
                  : Icons.store_mall_directory,
              color: statusColor,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isMessOpen ? 'Mess is open' : 'Mess is closed',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isMessOpen
                      ? 'Customers can see your mess today.'
                      : 'Customers will see closed status.',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),

          Switch(
            value: _isMessOpen,
            onChanged: (value) {
              setState(() {
                _isMessOpen = value;
              });
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TODAY MEAL CARD
// ============================================================

class _TodayMealCard extends StatelessWidget {
  const _TodayMealCard({
    required this.icon,
    required this.mealName,
    required this.memberCount,
    required this.timeLabel,
    required this.statusLabel,
  });

  final IconData icon;
  final String mealName;
  final int memberCount;
  final String timeLabel;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mealName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$memberCount members | $timeLabel',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),

          _StatusPill(label: statusLabel),
        ],
      ),
    );
  }
}

// ============================================================
// PENDING REQUESTS
// ============================================================

class _PendingRequestsCard extends StatelessWidget {
  const _PendingRequestsCard({
    required this.requestCount,
    required this.messId,
  });

  final int requestCount;
  final int messId;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PackageTypeSelector(messId: messId),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_add_alt_1_rounded,
                  color: Colors.white,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$requestCount new requests',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Check customer requests',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// QUICK ACTION GRID
// ============================================================

class _QuickActionGrid extends StatelessWidget {
  const _QuickActionGrid({required this.messId});

  final int messId;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickAction(Icons.group_rounded, 'Requests', () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PackageTypeSelector(messId: messId),
          ),
        );
      }),

      _QuickAction(Icons.people_alt_rounded, 'Members', () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MembersScreen()),
        );
      }),

      _QuickAction(Icons.schedule_rounded, 'Timings', () {
        Navigator.of(context).pushNamed(
          RouteConstants.editMess,
          arguments: EditSection.timings,
        );
      }),

      _QuickAction(Icons.event_busy_rounded, 'Closed days', () {
        Navigator.of(context).pushNamed(
          RouteConstants.editMess,
          arguments: EditSection.offDays,
        );
      }),

      _QuickAction(Icons.inventory_2_rounded, 'Packages', () {
        Navigator.of(context).pushNamed(
          RouteConstants.editMess,
          arguments: EditSection.packages,
        );
      }),

      _QuickAction(Icons.storefront_rounded, 'Mess profile', () {
        Navigator.of(context).pushNamed(RouteConstants.editMess);
      }),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.25,
      ),
      itemBuilder: (context, index) {
        final action = actions[index];

        return _QuickActionTile(action: action);
      },
    );
  }
}
// ============================================================
// QUICK ACTION TILE
// ============================================================

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: action.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            children: [
              Icon(action.icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  action.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SUPPORT CARD
// ============================================================

class _SupportCard extends StatelessWidget {
  const _SupportCard();

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Row(
        children: [
          const Icon(Icons.support_agent_rounded, color: AppColors.textMuted),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Need help?',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          TextButton(onPressed: () {}, child: const Text('Call support')),
        ],
      ),
    );
  }
}

// ============================================================
// PANEL
// ============================================================

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.margin});

  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: child,
    );
  }
}

// ============================================================
// STATUS PILL
// ============================================================

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ============================================================
// QUICK ACTION MODEL
// ============================================================
class _QuickAction {
  const _QuickAction(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}
