import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/members/monthly/data/monthly_members_out.dart';
import 'package:mess_demo_apk1/features/members/flexible/data/flexible_members_out.dart';
import 'package:mess_demo_apk1/features/members/provider/member_provider.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  int _selectedTab = 0;

  @override
  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(membersFutureProvider);

    return AppScaffold(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MembersHeader(
                onBack: () {
                  Navigator.pop(context);
                },
              ),

              const SizedBox(height: 16),

              Expanded(
                child: membersAsync.when(
                  loading: () {
                    return const Center(child: CircularProgressIndicator());
                  },

                  error: (error, stackTrace) {
                    return _MembersErrorState(
                      message: error.toString(),
                      onRetry: () {
                        ref.invalidate(membersFutureProvider);
                      },
                    );
                  },

                  data: (data) {
                    return _MembersContent(
                      monthlyMembers: data.monthly,
                      flexibleMembers: data.flexible,
                      selectedTab: _selectedTab,
                      onTabChanged: (index) {
                        setState(() {
                          _selectedTab = index;
                        });
                      },
                      onRefresh: () async {
                        await ref.refresh(membersFutureProvider.future);
                      },
                    );
                  },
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
// MEMBERS HEADER
// ============================================================

class _MembersHeader extends StatelessWidget {
  const _MembersHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),

        const SizedBox(width: 4),

        Text(
          'Members',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),

        const Spacer(),

        IconButton(
          onPressed: () {},
          tooltip: 'Search',
          icon: const Icon(Icons.search_rounded),
        ),
      ],
    );
  }
}

// ============================================================
// MEMBERS CONTENT
// ============================================================

class _MembersContent extends StatelessWidget {
  const _MembersContent({
    required this.monthlyMembers,
    required this.flexibleMembers,
    required this.selectedTab,
    required this.onTabChanged,
    required this.onRefresh,
  });

  final List<MessMemberOut> monthlyMembers;
  final List<MessFlexibleMemberOut> flexibleMembers;

  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final totalMembers = monthlyMembers.length + flexibleMembers.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ============================================================
        // SUMMARY
        // ============================================================
        _MembersSummaryCard(
          monthlyCount: monthlyMembers.length,
          flexibleCount: flexibleMembers.length,
          totalCount: totalMembers,
        ),

        const SizedBox(height: 16),

        // ============================================================
        // TOP SCROLL BAR / TAB SELECTOR
        // ============================================================
        _MemberTypeSelector(
          selectedIndex: selectedTab,
          monthlyCount: monthlyMembers.length,
          flexibleCount: flexibleMembers.length,
          onChanged: onTabChanged,
        ),

        const SizedBox(height: 14),

        // ============================================================
        // LIST
        // ============================================================
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: selectedTab == 0
                ? _MonthlyMembersList(members: monthlyMembers)
                : _FlexibleMembersList(members: flexibleMembers),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SUMMARY CARD
// ============================================================

class _MembersSummaryCard extends StatelessWidget {
  const _MembersSummaryCard({
    required this.monthlyCount,
    required this.flexibleCount,
    required this.totalCount,
  });

  final int monthlyCount;
  final int flexibleCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.people_alt_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total members',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  '$totalCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _SummaryCount(label: 'Monthly', count: monthlyCount),

              const SizedBox(height: 6),

              _SummaryCount(label: 'Flexible', count: flexibleCount),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SUMMARY COUNT
// ============================================================

class _SummaryCount extends StatelessWidget {
  const _SummaryCount({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label  $count',
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.9),
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// ============================================================
// MEMBER TYPE SELECTOR
// ============================================================

class _MemberTypeSelector extends StatelessWidget {
  const _MemberTypeSelector({
    required this.selectedIndex,
    required this.monthlyCount,
    required this.flexibleCount,
    required this.onChanged,
  });

  final int selectedIndex;

  final int monthlyCount;
  final int flexibleCount;

  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MemberTab(
              label: 'Monthly',
              count: monthlyCount,
              icon: Icons.calendar_month_rounded,
              selected: selectedIndex == 0,
              onTap: () {
                onChanged(0);
              },
            ),
          ),

          const SizedBox(width: 4),

          Expanded(
            child: _MemberTab(
              label: 'Flexible',
              count: flexibleCount,
              icon: Icons.event_repeat_rounded,
              selected: selectedIndex == 1,
              onTap: () {
                onChanged(1);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MEMBER TAB
// ============================================================

class _MemberTab extends StatelessWidget {
  const _MemberTab({
    required this.label,
    required this.count,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.chip),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : AppColors.textMuted,
              ),

              const SizedBox(width: 6),

              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textMuted,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),

              const SizedBox(width: 5),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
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
// MONTHLY MEMBERS LIST
// ============================================================

class _MonthlyMembersList extends StatelessWidget {
  const _MonthlyMembersList({required this.members});

  final List<MessMemberOut> members;

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return const _EmptyMembersState(
        icon: Icons.people_outline_rounded,
        title: 'No monthly members',
        message: 'There are no monthly members currently.',
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: members.length,
      separatorBuilder: (_, __) {
        return const SizedBox(height: 10);
      },
      itemBuilder: (context, index) {
        final member = members[index];

        return _MonthlyMemberCard(member: member);
      },
    );
  }
}

// ============================================================
// MONTHLY MEMBER CARD
// ============================================================

class _MonthlyMemberCard extends StatelessWidget {
  const _MonthlyMemberCard({required this.member});

  final MessMemberOut member;

  @override
  Widget build(BuildContext context) {
    return _MemberPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ========================================================
          // TOP
          // ========================================================
          Row(
            children: [
              _MemberAvatar(userId: member.user_id),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Member #${member.user_id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Monthly member',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              _MemberStatusPill(
                label: member.isExtendible ? 'Extendible' : 'Active',
              ),
            ],
          ),

          const SizedBox(height: 14),

          const Divider(height: 1, color: AppColors.border),

          const SizedBox(height: 12),

          // ========================================================
          // DETAILS
          // ========================================================
          Row(
            children: [
              Expanded(
                child: _MemberDetail(
                  icon: Icons.calendar_today_rounded,
                  label: 'Start date',
                  value: _formatDate(member.start_date),
                ),
              ),

              Expanded(
                child: _MemberDetail(
                  icon: Icons.event_rounded,
                  label: 'End date',
                  value: _formatDate(member.end_date),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _MemberDetail(
                  icon: Icons.monetization_on_rounded,
                  label: 'Coins',
                  value: _safeText(member.total_coins),
                ),
              ),

              Expanded(
                child: _MemberDetail(
                  icon: Icons.fastfood_rounded,
                  label: 'Food type',
                  value: _safeText(member.food_type),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _MemberDetail(
                  icon: Icons.room_service_rounded,
                  label: 'Service',
                  value: _safeText(member.service_offered),
                ),
              ),

              Expanded(
                child: _MemberDetail(
                  icon: Icons.inventory_2_rounded,
                  label: 'Package',
                  value: _safeText(member.package_type),
                ),
              ),
            ],
          ),

          if (member.is_carry_forward) ...[
            const SizedBox(height: 12),

            _CarryForwardInfo(points: member.carry_forward_points),
          ],
        ],
      ),
    );
  }
}

// ============================================================
// FLEXIBLE MEMBERS LIST
// ============================================================

class _FlexibleMembersList extends StatelessWidget {
  const _FlexibleMembersList({required this.members});

  final List<MessFlexibleMemberOut> members;

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return const _EmptyMembersState(
        icon: Icons.event_repeat_rounded,
        title: 'No flexible members',
        message: 'There are no flexible members currently.',
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: members.length,
      separatorBuilder: (_, __) {
        return const SizedBox(height: 10);
      },
      itemBuilder: (context, index) {
        final member = members[index];

        return _FlexibleMemberCard(member: member, index: index);
      },
    );
  }
}

// ============================================================
// FLEXIBLE MEMBER CARD
// ============================================================

class _FlexibleMemberCard extends StatelessWidget {
  const _FlexibleMemberCard({required this.member, required this.index});

  final MessFlexibleMemberOut member;
  final int index;

  @override
  Widget build(BuildContext context) {
    return _MemberPanel(
      child: Row(
        children: [
          _MemberAvatar(userId: index + 1),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flexible member #${index + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  'Flexible membership',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _safeText(member),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MEMBER PANEL
// ============================================================

class _MemberPanel extends StatelessWidget {
  const _MemberPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
// MEMBER AVATAR
// ============================================================

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.userId});

  final int userId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(
          _avatarText(userId),
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  String _avatarText(int id) {
    if (id <= 0) {
      return '?';
    }

    return id.toString().length >= 2
        ? id.toString().substring(0, 2)
        : id.toString();
  }
}

// ============================================================
// MEMBER DETAIL
// ============================================================

class _MemberDetail extends StatelessWidget {
  const _MemberDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),

        const SizedBox(width: 7),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================
// CARRY FORWARD INFO
// ============================================================

class _CarryForwardInfo extends StatelessWidget {
  const _CarryForwardInfo({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.sync_alt_rounded,
            size: 18,
            color: AppColors.primary,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              'Carry forward: $points points',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// STATUS PILL
// ============================================================

class _MemberStatusPill extends StatelessWidget {
  const _MemberStatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class _EmptyMembersState extends StatelessWidget {
  const _EmptyMembersState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 70),

        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, size: 30, color: AppColors.primary),
          ),
        ),

        const SizedBox(height: 16),

        Center(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ),

        const SizedBox(height: 6),

        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// ERROR STATE
// ============================================================

class _MembersErrorState extends StatelessWidget {
  const _MembersErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: AppColors.danger,
                size: 30,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Could not load members',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// NULL / SAFE TEXT HELPERS
// ============================================================

String _safeText(Object? value) {
  if (value == null) {
    return '-';
  }

  final text = value.toString().trim();

  if (text.isEmpty || text == 'null') {
    return '-';
  }

  return text;
}

// ============================================================
// DATE HELPER
// ============================================================

String _formatDate(DateTime? date) {
  if (date == null) {
    return '-';
  }

  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString();

  return '$day/$month/$year';
}
