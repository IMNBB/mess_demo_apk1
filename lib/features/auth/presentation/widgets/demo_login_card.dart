import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/auth/data/demo_login_profiles.dart';

class DemoLoginCard extends StatelessWidget {
  const DemoLoginCard({required this.profile, required this.onTap, super.key});

  final DemoLoginProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(profile.email, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 2),
              const Text(
                'Password: Password123',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _title {
    return switch (profile.nextScreen) {
      'add_mess_basic_details' ||
      'add_mess_service_options' ||
      'add_mess_timings' ||
      'add_mess_packages' ||
      'add_mess_review' => 'Owner draft in progress',
      'mess_review' => 'Owner pending review',
      'owner_dashboard' => 'Verified owner',
      'join_request_pending' => 'Customer request pending',
      'customer_dashboard' => 'Customer active service',
      _ => 'Business choice',
    };
  }
}
