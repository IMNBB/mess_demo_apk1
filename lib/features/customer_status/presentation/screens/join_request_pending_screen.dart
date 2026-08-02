import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class JoinRequestPendingScreen extends StatelessWidget {
  const JoinRequestPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = AppPreferences.instance;
    final messName = prefs.readString(
      key: AppPreferences.keyMessName,
      defaultValue: 'the mess',
    );
    final pendingCount =
        prefs.readInt(
          key: AppPreferences.keyPendingRequestCount,
          defaultValue: 1,
        ) ??
        1;

    return AppScaffold(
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
                Icons.schedule_rounded,
                color: AppColors.amber,
                size: 36,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Request under review',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              'Your request for $messName is waiting for owner approval.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Pending requests: $pendingCount',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
