import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  bool _isMessOpen = true;

  @override
  Widget build(BuildContext context) {
    final prefs = AppPreferences.instance;
    final firstName =
        prefs.readString(
          key: AppPreferences.keyFirstName,
          defaultValue: 'Owner',
        ) ??
        'Owner';
    final messName =
        prefs.readString(
          key: AppPreferences.keyMessName,
          defaultValue: 'Your mess',
        ) ??
        'Your mess';

    return AppScaffold(
      child: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _OwnerHeader(firstName: firstName, messName: messName),
            const SizedBox(height: 18),
            _MessStatusCard(
              isOpen: _isMessOpen,
              onChanged: (value) => setState(() => _isMessOpen = value),
            ),
            const SizedBox(height: 18),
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
            const _PendingRequestsCard(requestCount: 3),
            const SizedBox(height: 18),
            Text(
              'Quick work',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            const _QuickActionGrid(),
            const SizedBox(height: 18),
            const _SupportCard(),
          ],
        ),
      ),
    );
  }
}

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

class _MessStatusCard extends StatelessWidget {
  const _MessStatusCard({required this.isOpen, required this.onChanged});

  final bool isOpen;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final statusColor = isOpen ? AppColors.primary : AppColors.danger;
    final statusSoft = isOpen ? AppColors.primarySoft : AppColors.dangerSoft;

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
              isOpen ? Icons.storefront_rounded : Icons.store_mall_directory,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOpen ? 'Mess is open' : 'Mess is closed',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOpen
                      ? 'Customers can see your mess today.'
                      : 'Customers will see closed status.',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Switch(value: isOpen, onChanged: onChanged),
        ],
      ),
    );
  }
}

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

class _PendingRequestsCard extends StatelessWidget {
  const _PendingRequestsCard({required this.requestCount});

  final int requestCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: () {},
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

class _QuickActionGrid extends StatelessWidget {
  const _QuickActionGrid();

  @override
  Widget build(BuildContext context) {
    const actions = [
      _QuickAction(Icons.group_rounded, 'Requests'),
      _QuickAction(Icons.people_alt_rounded, 'Members'),
      _QuickAction(Icons.schedule_rounded, 'Timings'),
      _QuickAction(Icons.event_busy_rounded, 'Closed days'),
      _QuickAction(Icons.inventory_2_rounded, 'Packages'),
      _QuickAction(Icons.storefront_rounded, 'Mess profile'),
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
        onTap: () {},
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

class _QuickAction {
  const _QuickAction(this.icon, this.label);

  final IconData icon;
  final String label;
}
