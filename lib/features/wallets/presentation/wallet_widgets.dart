import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart'
    show formatDate;
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/customer_requests/presentation/request_card.dart';
import 'package:mess_demo_apk1/features/wallets/data/my_wallet.dart';

/// The words of a wallet status: Active, Blocked (the server's `frozen`), Expired,
/// Carried forward, Cancelled. An unknown status is shown as it is.
String walletStatusLabel(AppLocalizations l, String status) {
  return switch (status) {
    'active' => l.text('home.statusActive'),
    'frozen' => l.text('home.statusBlocked'),
    'expired' => l.text('requests.statusExpired'),
    'carried_forward' => l.text('wallets.statusCarried'),
    'cancelled' => l.text('requests.statusCancelled'),
    _ => status,
  };
}

/// The status chip of a wallet (same pill as the request cards).
class WalletStatusPill extends StatelessWidget {
  const WalletStatusPill({super.key, required this.status, required this.l});

  final String status;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final (color, background) = switch (status) {
      'active' => (AppColors.primary, AppColors.primarySoft),
      'frozen' => (AppColors.danger, AppColors.dangerSoft),
      'carried_forward' => (AppColors.amber, AppColors.amberSoft),
      _ => (AppColors.textMuted, AppColors.border),
    };
    return StatusPill(
      label: walletStatusLabel(l, status),
      color: color,
      background: background,
    );
  }
}

/// "5 days left" or "Starts at your first scan, scan by 12 Jan 2026"; null when neither
/// is known (a finished wallet).
String? walletTimeLine(AppLocalizations l, MyWallet wallet) {
  final daysLeft = wallet.daysLeft;
  final activateBy = wallet.activateBy;
  if (daysLeft != null) {
    return l.text('home.daysLeft').replaceAll('{n}', '$daysLeft');
  }
  if (activateBy != null) {
    return l
        .text('home.startsAtFirstScan')
        .replaceAll('{date}', formatDate(activateBy));
  }
  return null;
}

/// "Monthly · Dine-in · Veg" of a wallet.
String walletDetailsLine(AppLocalizations l, MyWallet wallet) {
  final kindLabel = wallet.kind == RequestKind.flexible
      ? l.text('requests.kindFlexible')
      : l.text('requests.kindMonthly');
  return <String>[
    kindLabel,
    if (wallet.meals.isCombo) l.text('combo.badge'),
    if (wallet.serviceOfferedName != null) wallet.serviceOfferedName!,
    if (wallet.serviceTypeName != null) wallet.serviceTypeName!,
  ].join(' · ');
}

/// The mess name of a wallet, or "Mess" when the server sent none.
String walletMessName(AppLocalizations l, MyWallet wallet) {
  final name = wallet.messName?.trim();
  return (name == null || name.isEmpty) ? l.text('requests.unknownMess') : name;
}
