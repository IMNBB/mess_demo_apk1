import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class MessReviewScreen extends StatelessWidget {
  const MessReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = AppPreferences.instance;
    final messName = prefs.readString(
      key: AppPreferences.keyMessName,
      defaultValue: 'Your mess',
    );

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
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.hourglass_top_rounded,
                color: AppColors.amber,
                size: 36,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Your mess is under verification',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              '$messName has been sent to Messwala for review. We will show your owner page after verification is completed.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: const Column(
                children: [
                  _InfoRow(label: 'Status', value: 'Pending'),
                  _InfoRow(label: 'Next step', value: 'Wait for admin review'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
