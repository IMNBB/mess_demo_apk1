import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart'
    show formatDate;
import 'package:mess_demo_apk1/features/customer_requests/presentation/request_card.dart'
    show StatusPill;
import 'package:mess_demo_apk1/features/members/flexible/data/flexible_members_out.dart';
import 'package:mess_demo_apk1/features/members/monthly/data/monthly_members_out.dart';
import 'package:mess_demo_apk1/features/members/presentaion/member_scans_section.dart';

/// One row of the owner's monthly or flexible member list, in one shape for the member
/// cards and the member detail screen. Only data already in the list row; any value may
/// be null (a missing key).
class OwnerMemberView {
  const OwnerMemberView({
    required this.isMonthly,
    required this.customer,
    this.memberId,
    this.name,
    this.phone,
    this.mealName,
    this.serviceOfferedName,
    this.serviceTypeName,
    this.status,
    this.coinsLeft,
    this.daysLeft,
    this.startDate,
    this.endDate,
    this.lastValidDay,
    this.joinedDate,
    this.isCarryForward,
    this.carryForwardPoints,
    this.isExtendible,
    this.extendedDays,
    this.isCombo = false,
  });

  factory OwnerMemberView.monthly(MessMemberOut m) {
    return OwnerMemberView(
      isMonthly: true,
      customer: m.customer,
      memberId: m.memberId,
      name: m.memberName,
      phone: m.memberPhone,
      mealName: m.meals.label ?? m.foodTypeName,
      isCombo: m.meals.isCombo,
      serviceOfferedName: m.serviceOfferedName,
      serviceTypeName: m.serviceTypeName,
      status: m.status,
      coinsLeft: m.coinsLeft ?? m.total_coins,
      daysLeft: m.daysLeft,
      startDate: m.start_date,
      endDate: m.end_date,
      lastValidDay: m.lastValidDay,
      joinedDate: m.joinedDate,
      isCarryForward: m.is_carry_forward,
      carryForwardPoints: m.carry_forward_points,
      isExtendible: m.isExtendible,
      extendedDays: m.extended_days,
    );
  }

  /// A flexible row has no carry-forward or extend settings: those stay null (hidden).
  factory OwnerMemberView.flexible(MessFlexibleMemberOut m) {
    return OwnerMemberView(
      isMonthly: false,
      customer: m.customer,
      memberId: m.memberId,
      name: m.memberName,
      phone: m.memberPhone,
      mealName: m.foodTypeName,
      serviceOfferedName: m.serviceOfferedName,
      serviceTypeName: m.serviceTypeName,
      status: m.status,
      coinsLeft: m.coinsLeft ?? m.total_coins,
      daysLeft: m.daysLeft,
      startDate: m.start_date,
      endDate: m.end_date,
      lastValidDay: m.lastValidDay,
      joinedDate: m.joinedDate,
    );
  }

  final bool isMonthly;
  /// The customer's code, only used to group rows. Never shown.
  final String customer;

  /// The member row id (`member_id`), used for the scan history; null when not sent.
  final String? memberId;
  final String? name;
  final String? phone;
  final String? mealName;
  final String? serviceOfferedName;
  final String? serviceTypeName;
  final String? status;
  final int? coinsLeft;
  final int? daysLeft;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? lastValidDay;

  /// The member's join date; null (shown as "-") when the server sent none.
  final DateTime? joinedDate;
  final bool? isCarryForward;
  final int? carryForwardPoints;
  final bool? isExtendible;
  final int? extendedDays;

  /// A combo package member: [mealName] lists all its meals ("Lunch + Dinner").
  final bool isCombo;

  /// The member's name, or "Member" when the server sent none.
  String displayName(AppLocalizations l) {
    final text = name?.trim();
    if (text != null && text.isNotEmpty) {
      return text;
    }
    return l.text('ownerMembers.fallbackName');
  }

  /// "Monthly" or "Flexible".
  String kindLabel(AppLocalizations l) => isMonthly
      ? l.text('ownerMembers.kindMonthly')
      : l.text('ownerMembers.kindFlexible');

  /// "Dine-in · Veg" from the service names; null when neither is known.
  String? get serviceLine {
    final parts = <String>[
      if (serviceOfferedName != null) serviceOfferedName!,
      if (serviceTypeName != null) serviceTypeName!,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// "5 days left"; "Starts at first scan" when the wallet has no days yet and was never
  /// started (and is not expired); null when nothing is known.
  String? daysLeftText(AppLocalizations l) {
    if (daysLeft != null) {
      return l.text('ownerMembers.daysLeftValue').replaceAll('{n}', '$daysLeft');
    }
    if (startDate == null && status != 'expired') {
      return l.text('ownerMembers.startsAtFirstScan');
    }
    return null;
  }
}

/// The words of a member status: Active, Blocked (the server's `frozen`), Expired. An
/// unknown status is shown as it is.
String ownerMemberStatusLabel(AppLocalizations l, String status) {
  return switch (status) {
    'active' => l.text('ownerMembers.statusActive'),
    'frozen' => l.text('ownerMembers.statusBlocked'),
    'expired' => l.text('ownerMembers.statusExpired'),
    _ => status,
  };
}

/// The status chip of a member (same pill as the request and wallet cards).
class OwnerMemberStatusPill extends StatelessWidget {
  const OwnerMemberStatusPill({super.key, required this.status, required this.l});

  final String status;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final (color, background) = switch (status) {
      'active' => (AppColors.primary, AppColors.primarySoft),
      'frozen' => (AppColors.danger, AppColors.dangerSoft),
      _ => (AppColors.textMuted, AppColors.border),
    };
    return StatusPill(
      label: ownerMemberStatusLabel(l, status),
      color: color,
      background: background,
    );
  }
}

/// One member in full, from the list row only (no extra call): name, phone, meal,
/// package kind, service, status, coins left, days left, join date, start date, end date, last
/// valid day (grace days included) and, for a monthly member, the extend and carry
/// settings. A missing value is shown as "-".
class MemberDetailScreen extends ConsumerWidget {
  const MemberDetailScreen({super.key, required this.member});

  final OwnerMemberView member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final status = member.status;
    String yesNo(bool value) =>
        value ? l.text('ownerMembers.yes') : l.text('ownerMembers.no');

    return AppScaffold(
      showBackButton: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.text('ownerMembers.detailTitle'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),

            // Name, phone and status.
            _DetailPanel(
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.displayName(l),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (member.phone != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            member.phone!,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (status != null) ...[
                    const SizedBox(width: 8),
                    OwnerMemberStatusPill(status: status, l: l),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            _DetailSection(
              title: l.text('ownerMembers.sectionBasic'),
              rows: [
                (l.text('ownerMembers.phone'), _dash(member.phone)),
                (
                  l.text(member.isCombo ? 'combo.members.meals' : 'ownerMembers.meal'),
                  _dash(member.mealName),
                ),
                (l.text('ownerMembers.packageKind'), member.kindLabel(l)),
                (l.text('ownerMembers.service'), _dash(member.serviceLine)),
              ],
            ),
            const SizedBox(height: 12),

            _DetailSection(
              title: l.text('ownerMembers.sectionCoins'),
              rows: [
                (l.text('ownerMembers.coinsLeft'), _dash(member.coinsLeft)),
                (
                  l.text('ownerMembers.daysLeft'),
                  _dash(member.daysLeftText(l)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _DetailSection(
              title: l.text('ownerMembers.sectionDates'),
              rows: [
                (l.text('ownerMembers.joined'), formatDate(member.joinedDate)),
                (l.text('ownerMembers.startDate'), formatDate(member.startDate)),
                (l.text('ownerMembers.endDate'), formatDate(member.endDate)),
                (
                  l.text('ownerMembers.lastValidDay'),
                  formatDate(member.lastValidDay),
                ),
              ],
            ),

            if (member.isMonthly) ...[
              const SizedBox(height: 12),
              _DetailSection(
                title: l.text('ownerMembers.sectionSettings'),
                rows: [
                  if (member.isExtendible != null)
                    (
                      l.text('ownerMembers.extendable'),
                      yesNo(member.isExtendible!),
                    ),
                  if (member.extendedDays != null)
                    (
                      l.text('ownerMembers.extendedDays'),
                      '${member.extendedDays}',
                    ),
                  if (member.isCarryForward != null)
                    (
                      l.text('ownerMembers.carryForward'),
                      yesNo(member.isCarryForward!),
                    ),
                  if (member.carryForwardPoints != null)
                    (
                      l.text('ownerMembers.carryForwardPoints'),
                      '${member.carryForwardPoints}',
                    ),
                ],
              ),
            ],

            if (member.memberId != null) ...[
              const SizedBox(height: 12),
              MemberScansSection(
                l: l,
                isMonthly: member.isMonthly,
                memberId: member.memberId!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "-" for a missing or empty value, never "null".
String _dash(Object? value) {
  if (value == null) {
    return '-';
  }
  final text = value.toString().trim();
  return text.isEmpty ? '-' : text;
}

class _DetailPanel extends StatelessWidget {
  const _DetailPanel({required this.child});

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

/// A titled card of label / value lines.
class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }
    return _DetailPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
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
