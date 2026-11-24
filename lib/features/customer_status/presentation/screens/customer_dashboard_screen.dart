import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/secondary_button.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class CustomerDashboardScreen extends StatelessWidget {
  const CustomerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = AppPreferences.instance;
    final messName = prefs.readString(
      key: AppPreferences.keyMessName,
      defaultValue: 'your mess',
    );
    final activeCount =
        prefs.readInt(
          key: AppPreferences.keyActiveMembershipCount,
          defaultValue: 0,
        ) ??
        0;
    final pendingCount =
        prefs.readInt(
          key: AppPreferences.keyPendingRequestCount,
          defaultValue: 0,
        ) ??
        0;

    return AppScaffold(
      showSignOut: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.restaurant_rounded,
                color: AppColors.primary,
                size: 36,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Your meal service is active',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              'You have an active service at $messName. Pending requests will be shown separately and will not block active meals.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            _CountTile(label: 'Active services', value: activeCount),
            _CountTile(label: 'Pending requests', value: pendingCount),
            const SizedBox(height: 16),
            const _EditProfileButton(),
          ],
        ),
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            constraints: const BoxConstraints(minWidth: 32),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value.toString(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the profile form in edit mode (it loads the saved profile and sends only changes).
class _EditProfileButton extends ConsumerWidget {
  const _EditProfileButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations(ref.watch(selectedLanguageProvider));
    return SecondaryButton(
      label: localizations.text('customerForm.editProfile'),
      icon: Icons.edit_rounded,
      onPressed: () => Navigator.of(
        context,
      ).pushNamed(RouteConstants.customerForm, arguments: true),
    );
  }
}
