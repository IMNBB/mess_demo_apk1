import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/business_choice/presentation/widgets/business_choice_card.dart';

class BusinessChoiceScreen extends ConsumerWidget {
  const BusinessChoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(selectedLanguageProvider);
    final localizations = AppLocalizations(language);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 36),
          Text(
            localizations.text('business.title'),
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            localizations.text('business.subtitle'),
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          BusinessChoiceCard(
            icon: Icons.group_add_rounded,
            title: localizations.text('business.joinTitle'),
            subtitle: localizations.text('business.joinSubtitle'),
            onTap: () =>
                Navigator.of(context).pushNamed(RouteConstants.customerForm),
          ),
          const SizedBox(height: 14),
          BusinessChoiceCard(
            icon: Icons.storefront_rounded,
            title: localizations.text('business.addTitle'),
            subtitle: localizations.text('business.addSubtitle'),
            onTap: () =>
                Navigator.of(context).pushNamed(RouteConstants.addMessStart),
          ),
        ],
      ),
    );
  }
}
