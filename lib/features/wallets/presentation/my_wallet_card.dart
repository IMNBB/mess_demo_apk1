import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart'
    show formatDate;
import 'package:mess_demo_apk1/features/customer_requests/presentation/request_card.dart';
import 'package:mess_demo_apk1/features/wallets/data/my_wallet.dart';
import 'package:mess_demo_apk1/features/wallets/presentation/wallet_widgets.dart';

/// One wallet of the My wallets list: the same fields as the home wallet card plus the
/// status chip. Tapping calls [onTap] (the detail screen).
class MyWalletCard extends StatelessWidget {
  const MyWalletCard({
    super.key,
    required this.wallet,
    required this.l,
    required this.onTap,
  });

  final MyWallet wallet;
  final AppLocalizations l;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final timeLine = walletTimeLine(l, wallet);
    final endDate = wallet.endDate;
    const muted = TextStyle(color: AppColors.textMuted);
    final mealName = wallet.foodTypeName;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: AppShadows.card,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          walletMessName(l, wallet),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 8),
                      WalletStatusPill(status: wallet.status, l: l),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        mealIconFor(mealName),
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          mealName ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(walletDetailsLine(l, wallet), style: muted),
                  const SizedBox(height: 12),
                  Text(
                    l
                        .text('home.coinsLeft')
                        .replaceAll('{n}', '${wallet.coinsLeft}'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  if (timeLine != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      timeLine,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                  if (endDate != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      l
                          .text('home.validTill')
                          .replaceAll('{date}', formatDate(endDate)),
                      style: muted,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
