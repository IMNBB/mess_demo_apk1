import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_language.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/auth/presentation/sign_out_action.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/future_provider.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/screens/edit_mess_screen.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

/// The owner Settings tab: the mess (Edit mess and its sections), Language, Account
/// details (read only) and Sign out. Same building blocks as the customer Settings tab.
class OwnerSettingsTab extends ConsumerWidget {
  const OwnerSettingsTab({super.key});

  void _editMess(BuildContext context, [EditSection? section]) {
    Navigator.of(context).pushNamed(RouteConstants.editMess, arguments: section);
  }

  Future<void> _chooseLanguage(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
  ) async {
    final current = ref.read(selectedLanguageProvider);
    final chosen = await showModalBottomSheet<AppLanguage>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l.text('settings.language'),
                  style: Theme.of(
                    sheetContext,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            for (final language in AppLanguage.values)
              ListTile(
                title: Text(language.label),
                trailing: language == current
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(language),
              ),
          ],
        ),
      ),
    );
    if (chosen != null) {
      // The app's existing language mechanism (the same state the welcome screen sets).
      ref.read(selectedLanguageProvider.notifier).state = chosen;
    }
  }

  Future<void> _confirmSignOut(BuildContext context, AppLocalizations l) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.text('settings.signOutTitle')),
        content: Text(l.text('settings.signOutBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.text('settings.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l.text('auth.signOut'),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await signOutAndExit(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(selectedLanguageProvider);
    final l = AppLocalizations(language);
    final prefs = AppPreferences.instance;

    // Name and email are what the app stored at sign-in. The app holds no phone for an
    // owner account; the only phone it has is the mess phone (from the mess details the
    // Home already loads).
    final name = [
      prefs.readString(key: AppPreferences.keyFirstName),
      prefs.readString(key: AppPreferences.keyLastName),
    ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
    final email = prefs.readString(key: AppPreferences.keyEmail);
    final messPhone = ref.watch(messDetailsFutureProvider).valueOrNull?.phone;
    String valueOrDash(String? value) =>
        value == null || value.isEmpty ? '-' : value;

    return AppScaffold(
      embedded: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.text('ownerNav.settings'),
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          _SectionHeader(l.text('ownerNav.messSection')),
          _SettingsCard(
            children: [
              _Tile(
                icon: Icons.storefront_rounded,
                title: l.text('ownerNav.editMess'),
                onTap: () => _editMess(context),
              ),
              _Tile(
                icon: Icons.schedule_rounded,
                title: l.text('ownerNav.timings'),
                onTap: () => _editMess(context, EditSection.timings),
              ),
              _Tile(
                icon: Icons.event_busy_rounded,
                title: l.text('ownerNav.closedDays'),
                onTap: () => _editMess(context, EditSection.offDays),
              ),
              _Tile(
                icon: Icons.inventory_2_rounded,
                title: l.text('ownerNav.packages'),
                onTap: () => _editMess(context, EditSection.packages),
              ),
              _Tile(
                icon: Icons.restaurant_menu_rounded,
                title: l.text('menu.title'),
                onTap: () =>
                    Navigator.of(context).pushNamed(RouteConstants.ownerMenu),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionHeader(l.text('settings.preferencesSection')),
          _SettingsCard(
            children: [
              _Tile(
                icon: Icons.language_rounded,
                title: l.text('settings.language'),
                value: language.label,
                onTap: () => _chooseLanguage(context, ref, l),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionHeader(l.text('settings.accountSection')),
          _SettingsCard(
            children: [
              _Tile(
                icon: Icons.person_outline_rounded,
                title: l.text('settings.name'),
                value: valueOrDash(name),
              ),
              _Tile(
                icon: Icons.email_outlined,
                title: l.text('settings.email'),
                value: valueOrDash(email),
              ),
              _Tile(
                icon: Icons.phone_outlined,
                title: l.text('ownerNav.messPhone'),
                value: valueOrDash(messPhone),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SettingsCard(
            children: [
              _Tile(
                icon: Icons.logout_rounded,
                title: l.text('auth.signOut'),
                color: AppColors.danger,
                onTap: () => _confirmSignOut(context, l),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// A rounded card (same look as the other cards) holding tiles separated by dividers.
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One row: an icon, a title and an optional value; tappable when [onTap] is set (a
/// chevron then shows), read only otherwise.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.primary;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color == null ? AppColors.primarySoft : AppColors.dangerSoft,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Icon(icon, color: tint, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: color ?? AppColors.textPrimary,
        ),
      ),
      subtitle: value == null
          ? null
          : Text(value!, style: const TextStyle(color: AppColors.textMuted)),
      trailing: onTap == null
          ? null
          : const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
            ),
    );
  }
}
