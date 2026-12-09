import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/owner_request_row.dart';

/// One card for a customer with two or more pending requests: the name and phone, then a row
/// per meal (meal, package, service, expiry) with its own Deny and Allow, and Deny all /
/// Allow all for the whole card. The screen does the calls; this widget only shows them.
class GroupedRequestCard extends StatelessWidget {
  const GroupedRequestCard({
    super.key,
    required this.l,
    required this.rows,
    required this.expiryText,
    required this.isBusy,
    required this.onAllow,
    required this.onDeny,
    required this.onAllowAll,
    required this.onDenyAll,
  });

  final AppLocalizations l;

  /// The pending rows of one customer (two or more).
  final List<OwnerRequestRow> rows;

  /// "Expires 12/12/2026 10:30" for a row.
  final String Function(OwnerRequestRow row) expiryText;

  /// True while a decision for this card is being sent (all buttons are off).
  final bool isBusy;

  final void Function(OwnerRequestRow row) onAllow;
  final void Function(OwnerRequestRow row) onDeny;
  final VoidCallback onAllowAll;
  final VoidCallback onDenyAll;

  @override
  Widget build(BuildContext context) {
    final user = rows.first.user;
    final phone = user?.phone;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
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
                      user?.fullName ?? 'Unknown user',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (phone != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        phone,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: Text(
                  l
                      .text('ownerGroup.mealsCount')
                      .replaceAll('{n}', '${rows.length}'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final row in rows) _MealRow(
            l: l,
            row: row,
            expiry: expiryText(row),
            isBusy: isBusy,
            onAllow: () => onAllow(row),
            onDeny: () => onDeny(row),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isBusy ? null : onDenyAll,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  child: Text(l.text('ownerGroup.denyAll')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: isBusy ? null : onAllowAll,
                  child: isBusy
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.text('ownerGroup.allowAll')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.l,
    required this.row,
    required this.expiry,
    required this.isBusy,
    required this.onAllow,
    required this.onDeny,
  });

  final AppLocalizations l;
  final OwnerRequestRow row;
  final String expiry;
  final bool isBusy;
  final VoidCallback onAllow;
  final VoidCallback onDeny;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (row.packageName != null) row.packageName!,
      if (row.serviceLine != null) row.serviceLine!,
    ].join(' · ');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            row.mealName ?? l.text('ownerMembers.meal'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              details,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
          const SizedBox(height: 3),
          Text(
            expiry,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isBusy ? null : onDeny,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  child: Text(l.text('ownerGroup.deny')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: isBusy ? null : onAllow,
                  child: Text(l.text('ownerGroup.allow')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
