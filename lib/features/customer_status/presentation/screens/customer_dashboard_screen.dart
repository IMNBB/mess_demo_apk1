import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart' show formatDate;
import 'package:mess_demo_apk1/features/auth/data/app_status_response.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/customer_requests/presentation/request_card.dart';
import 'package:mess_demo_apk1/features/customer_requests/provider/my_requests_provider.dart';
import 'package:mess_demo_apk1/features/customer_shell/provider/customer_tab_provider.dart';
import 'package:mess_demo_apk1/features/menu/presentation/member_menu_sections.dart';
import 'package:mess_demo_apk1/features/menu/provider/menu_providers.dart';
import 'package:mess_demo_apk1/features/wallets/presentation/wallet_detail_screen.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

/// The customer home, the first tab of the customer shell (it has no Scaffold of its own).
/// It loads the first page of both request lists, the memberships of `/auth/app-status`
/// and the masters, and shows one of three states: a fresh customer (greeting, welcome
/// line, empty wallets card), a customer with live pending requests (those cards first),
/// or a member (wallet cards first). Finding a mess switches to the Search tab.
class CustomerDashboardScreen extends ConsumerStatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  ConsumerState<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState
    extends ConsumerState<CustomerDashboardScreen> {
  bool _redirectingToProfile = false;

  Future<void> _refresh() async {
    ref.invalidate(customerHomeProvider);
    ref.invalidate(memberTodayMenuProvider);
    try {
      await ref.read(customerHomeProvider.future);
    } catch (_) {
      // The error state of the screen shows it.
    }
  }

  void _retry() {
    ref.invalidate(mastersProvider);
    ref.invalidate(customerHomeProvider);
  }

  /// An old account that never filled the profile: send it to the profile form (which
  /// comes back to this home when saved).
  void _goToProfileForm() {
    if (_redirectingToProfile) return;
    _redirectingToProfile = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(RouteConstants.customerForm);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final home = ref.watch(customerHomeProvider);

    return AppScaffold(
      embedded: true,
      onRefresh: _refresh,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: home.when(
          skipLoadingOnReload: true,
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Column(
              children: [
                Text(apiErrorText(error, l), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _retry,
                  child: Text(l.text('common.retry')),
                ),
              ],
            ),
          ),
          data: (data) {
            if (!data.status.customerProfileCompleted) {
              _goToProfileForm();
              return const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _HomeContent(data: data, l: l);
          },
        ),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.data, required this.l});

  final CustomerHomeData data;
  final AppLocalizations l;

  // A wallet card opens its detail (pushed over the bar); without a wallet id the Wallets
  // tab is selected instead. After coming back the home loads again.
  Future<void> _openWallet(
    BuildContext context,
    WidgetRef ref,
    ActiveMembership membership,
  ) async {
    final walletId = membership.walletId;
    if (walletId == null) {
      ref.read(customerTabProvider.notifier).state = CustomerTab.wallets;
      return;
    }
    await Navigator.of(context).pushNamed(
      RouteConstants.walletDetail,
      arguments: WalletDetailArgs(
        membership.packageKind == 'flexible'
            ? RequestKind.flexible
            : RequestKind.monthly,
        walletId,
      ),
    );
    ref.invalidate(customerHomeProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberships = data.memberships;
    final pending = data.pending;
    final recent = data.recentClosed;
    final isMember = memberships.isNotEmpty;
    final isFresh = !isMember && pending.isEmpty;
    final textTheme = Theme.of(context).textTheme;

    // The request cards also appear in the My mess tab: both lists load again.
    void reload() {
      ref.invalidate(customerHomeProvider);
      ref.invalidate(myRequestsProvider);
    }

    void goToSearch() =>
        ref.read(customerTabProvider.notifier).state = CustomerTab.search;

    Widget title(String key) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        l.text(key),
        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );

    List<Widget> requestCards(List<MyRequest> requests) => [
      for (final request in requests)
        MyRequestCard(
          key: ValueKey('${request.kind.name}-${request.requestId}'),
          request: request,
          masters: data.masters,
          onChanged: reload,
        ),
    ];

    final walletsSection = <Widget>[
      title('home.walletsTitle'),
      if (isMember)
        for (final membership in memberships)
          _WalletCard(
            membership: membership,
            masters: data.masters,
            l: l,
            onTap: () => _openWallet(context, ref, membership),
          )
      else
        _EmptyWalletsCard(
          text: l.text('home.walletsEmpty'),
          actionLabel: l.text('home.findMess'),
          onAction: goToSearch,
        ),
    ];

    final pendingSection = <Widget>[
      if (pending.isNotEmpty) ...[
        title('home.pendingTitle'),
        ...requestCards(pending),
      ],
    ];

    final recentSection = <Widget>[
      if (recent.isNotEmpty) ...[
        title('home.recentTitle'),
        ...requestCards(recent),
      ],
    ];

    // A short greeting with the first name saved at sign-in / profile save.
    final firstName = AppPreferences.instance.readString(
      key: AppPreferences.keyFirstName,
    );
    final greeting = (firstName == null || firstName.trim().isEmpty)
        ? l.text('nav.hello')
        : '${l.text('nav.hello')}, ${firstName.trim()}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (isFresh) ...[
          const SizedBox(height: 6),
          Text(
            l.text('home.welcomeSubtitle'),
            style: textTheme.bodyLarge?.copyWith(
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (isMember) ...[
          // Today's menu of the live wallets' meals (hidden when there is none).
          const MemberTodayMenuSection(),
          ...walletsSection,
          ...pendingSection,
          ...recentSection,
        ] else ...[
          ...pendingSection,
          ...recentSection,
          ...walletsSection,
        ],
      ],
    );
  }
}

class _EmptyWalletsCard extends StatelessWidget {
  const _EmptyWalletsCard({
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final String text;

  /// The 'Find a mess' action: it switches to the Search tab.
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.search_rounded),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

/// A wallet of an active membership: mess name, meal with an icon, package kind, service
/// and an Active (or Blocked) chip, the coins left, the days left or the start hint, and
/// the end date. A missing value is simply not shown; tapping opens the wallet detail.
class _WalletCard extends StatelessWidget {
  const _WalletCard({
    required this.membership,
    required this.masters,
    required this.l,
    required this.onTap,
  });

  final ActiveMembership membership;
  final Masters masters;
  final AppLocalizations l;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foodTypeId = membership.foodTypeId;
    final serviceOfferedId = membership.serviceOfferedId;
    final serviceTypeId = membership.serviceTypeId;
    // A combo wallet shows all its meals ("Lunch + Dinner").
    final mealName =
        membership.meals.label ??
        (foodTypeId == null ? null : masters.foodTypeName(foodTypeId));
    final serviceName = serviceOfferedId == null
        ? null
        : masters.serviceOfferedName(serviceOfferedId);
    final serviceTypeName = serviceTypeId == null
        ? null
        : masters.serviceTypeName(serviceTypeId);
    final kindLabel = membership.packageKind == 'flexible'
        ? l.text('requests.kindFlexible')
        : l.text('requests.kindMonthly');
    final details = <String>[
      kindLabel,
      if (membership.meals.isCombo) l.text('combo.badge'),
      if (serviceName != null) serviceName,
      if (serviceTypeName != null) serviceTypeName,
    ].join(' · ');

    final coins = membership.coinsLeft;
    final daysLeft = membership.daysLeft;
    final activateBy = membership.activateBy;
    final endDate = membership.endDate;
    final blocked = membership.walletStatus == 'frozen';
    final muted = const TextStyle(color: AppColors.textMuted);
    final String? timeLine = daysLeft != null
        ? l.text('home.daysLeft').replaceAll('{n}', '$daysLeft')
        : activateBy != null
        ? l
              .text('home.startsAtFirstScan')
              .replaceAll('{date}', formatDate(activateBy))
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          width: double.infinity,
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
                          membership.messName.isEmpty
                              ? l.text('requests.unknownMess')
                              : membership.messName,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusPill(
                        label: blocked
                            ? l.text('home.statusBlocked')
                            : l.text('home.statusActive'),
                        color: blocked ? AppColors.danger : AppColors.primary,
                        background: blocked
                            ? AppColors.dangerSoft
                            : AppColors.primarySoft,
                      ),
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
                  Text(details, style: muted),
                  if (coins != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      l.text('home.coinsLeft').replaceAll('{n}', '$coins'),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                    ),
                  ],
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
