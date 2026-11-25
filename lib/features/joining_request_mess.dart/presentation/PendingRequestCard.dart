import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';

class PendingRequestCard extends StatelessWidget {
  const PendingRequestCard({
    super.key,
    required this.userName,
    required this.requestedServices,
    required this.onAllow,
    required this.onDeny,
    this.status = 'pending',
    this.userDetails = const [],
    this.rejectionReason,
  });

  final String userName;
  final List<String> requestedServices;
  final VoidCallback onAllow;
  final VoidCallback onDeny;

  /// Allow/Deny only show for a pending request; other rows show the status.
  final String status;

  /// Short lines under the name (phone, hometown, requested time, expiry).
  final List<String> userDetails;

  /// Shown on rejected rows.
  final String? rejectionReason;

  @override
  Widget build(BuildContext context) {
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
                child: Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          for (final line in userDetails) ...[
            const SizedBox(height: 4),
            Text(
              line,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],

          const SizedBox(height: 16),

          const Text(
            'Requested Details',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),

          const SizedBox(height: 10),

          if (requestedServices.isEmpty)
            const Text(
              'No services found',
              style: TextStyle(color: AppColors.textMuted),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: requestedServices.map((service) {
                final parts = service.split('\n');
                final title = parts.first;
                final value = parts.length > 1
                    ? parts.sublist(1).join('\n')
                    : '';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RichText(
                    text: TextSpan(
                      style: DefaultTextStyle.of(context).style,
                      children: [
                        TextSpan(
                          text: '$title\n',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: value,
                          style: const TextStyle(fontWeight: FontWeight.normal),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

          const SizedBox(height: 8),

          if (rejectionReason != null && rejectionReason!.isNotEmpty) ...[
            Text(
              'Reason: $rejectionReason',
              style: const TextStyle(color: AppColors.danger),
            ),
            const SizedBox(height: 8),
          ],

          if (status != 'pending')
            Text(
              'Status: ${status[0].toUpperCase()}${status.substring(1)}',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w800,
              ),
            )
          else
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDeny,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  child: const Text('Deny'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAllow,
                  child: const Text('Allow'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
