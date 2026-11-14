import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';

/// A small coloured label for a status such as `pending`, `verified` or `rejected`.
class AdminStatusPill extends StatelessWidget {
  const AdminStatusPill(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        humanize(status),
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static (Color, Color) _colors(String status) {
    switch (status) {
      case 'verified':
      case 'active':
      case 'approved':
        return (AppColors.primarySoft, AppColors.primary);
      case 'pending':
        return (AppColors.amberSoft, AppColors.amber);
      case 'rejected':
      case 'frozen':
      case 'expired':
      case 'cancelled':
        return (AppColors.dangerSoft, AppColors.danger);
      default:
        return (AppColors.border, AppColors.textMuted);
    }
  }
}
