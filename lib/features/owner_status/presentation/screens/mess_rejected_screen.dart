import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';

class MessRejectedScreen extends StatelessWidget {
  const MessRejectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.report_problem_rounded,
                color: AppColors.danger,
                size: 36,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Mess verification rejected',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              'Your mess details need correction. After we connect the API, this screen will show the rejection reason and edit option.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
