import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/admin_strings.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_api.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_user.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_info.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_state_views.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_status_pill.dart';

/// One user: profile facts, activity counts, and a card per membership with Block or
/// Unblock. The member id is used for the call only and is never shown.
class UserDetailScreen extends StatefulWidget {
  const UserDetailScreen({required this.user, super.key});

  final AdminUser user;

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  AdminUserDetail? _detail;
  bool _loading = true;
  String? _error;

  /// Member id of the membership whose block / unblock call is running.
  int? _busyKey;

  /// True while an owner account block / unblock call runs.
  bool _accountBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _errorText(Object error) =>
      error is ApiException ? error.message : AdminStrings.somethingWentWrong;

  /// Loads the detail. A failure keeps the data already shown and only shows a message
  /// when there is nothing to show yet.
  Future<void> _load() async {
    if (_detail == null) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final detail = await const AdminUserApi().detail(widget.user.userId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      if (_detail == null) {
        setState(() {
          _loading = false;
          _error = _errorText(error);
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AdminStrings.couldNotRefresh)));
      }
    }
  }

  /// Unique per membership: both kinds can use the same numeric id.
  int _key(AdminMembership m) => m.isMonthly ? m.memberId : -m.memberId;

  Future<void> _toggle(AdminMembership membership, {required bool block}) async {
    final detail = _detail;
    if (detail == null) return;
    final name = detail.fullName.isEmpty ? detail.email : detail.fullName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AdminStrings.blockTitle(block)),
        content: Text(
          AdminStrings.blockQuestion(
            block: block,
            name: name,
            mess: membership.messName,
            meal: membership.foodTypeName,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AdminStrings.cancel),
          ),
          FilledButton(
            style: block
                ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(block ? AdminStrings.block : AdminStrings.unblock),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busyKey = _key(membership));
    try {
      const api = AdminMemberApi();
      final result = block
          ? await api.block(
              monthly: membership.isMonthly,
              memberId: membership.memberId,
            )
          : await api.unblock(
              monthly: membership.isMonthly,
              memberId: membership.memberId,
            );
      if (result.message.isNotEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(result.message)));
      }
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_errorText(error))));
    }
    if (!mounted) return;
    setState(() => _busyKey = null);
    // Success or failure, show what the server says now (a 409 means it changed).
    await _load();
  }

  Future<void> _toggleAccount({required bool block}) async {
    final detail = _detail;
    if (detail == null) return;
    final name = detail.fullName.isEmpty ? detail.email : detail.fullName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AdminStrings.blockAccountTitle(block)),
        content: Text(AdminStrings.blockAccountQuestion(block: block, name: name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AdminStrings.cancel),
          ),
          FilledButton(
            style: block
                ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              block ? AdminStrings.blockAccount : AdminStrings.unblockAccount,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _accountBusy = true);
    try {
      const api = AdminUserApi();
      final result = block
          ? await api.block(detail.userId)
          : await api.unblock(detail.userId);
      if (result.message.isNotEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(result.message)));
      }
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_errorText(error))));
    }
    if (!mounted) return;
    setState(() => _accountBusy = false);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.user.fullName.isEmpty
        ? AdminStrings.userDetailTitle
        : widget.user.fullName;
    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: _body(),
    );
  }

  Widget _accountLabel(String text) => _accountBusy
      ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        )
      : Text(text);

  Widget _body() {
    final detail = _detail;
    if (detail == null) {
      if (_loading) {
        return const Center(child: CircularProgressIndicator());
      }
      return AdminErrorView(
        message: _error ?? AdminStrings.somethingWentWrong,
        onRetry: _load,
      );
    }

    final isOwner = detail.role == 'mess_owner';

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AdminSectionCard(
            title: AdminStrings.sectionProfile,
            children: [
              AdminInfoRow(
                label: AdminStrings.name,
                value: detail.fullName.isEmpty ? '-' : detail.fullName,
              ),
              AdminInfoRow(label: AdminStrings.email, value: detail.email),
              AdminInfoRow(
                label: AdminStrings.phone,
                value: detail.phoneNumber ?? '-',
              ),
              AdminInfoRow(
                label: AdminStrings.role,
                value: humanize(detail.role),
              ),
              AdminInfoRow(
                label: AdminStrings.emailVerified,
                value: detail.isEmailVerified
                    ? AdminStrings.yes
                    : AdminStrings.no,
              ),
              AdminInfoRow(
                label: AdminStrings.locked,
                value: detail.isLocked ? AdminStrings.yes : AdminStrings.no,
              ),
              AdminInfoRow(
                label: AdminStrings.joined,
                value: formatDateTime(detail.createdAt),
              ),
            ],
          ),
          if (isOwner)
            AdminSectionCard(
              title: AdminStrings.sectionAccount,
              children: [
                AdminInfoRow(
                  label: AdminStrings.accountStatus,
                  value: detail.isLocked
                      ? AdminStrings.accountBlocked
                      : AdminStrings.accountActive,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: detail.isLocked
                      ? FilledButton(
                          onPressed: _accountBusy
                              ? null
                              : () => _toggleAccount(block: false),
                          child: _accountLabel(AdminStrings.unblockAccount),
                        )
                      : OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            side: const BorderSide(color: AppColors.danger),
                          ),
                          onPressed: _accountBusy
                              ? null
                              : () => _toggleAccount(block: true),
                          child: _accountLabel(AdminStrings.blockAccount),
                        ),
                ),
              ],
            ),
          AdminSectionCard(
            title: AdminStrings.sectionActivity,
            children: [
              AdminInfoRow(
                label: AdminStrings.activeMonthlyWalletsShort,
                value: '${detail.activeMonthlyWallets}',
              ),
              AdminInfoRow(
                label: AdminStrings.activeFlexibleWalletsShort,
                value: '${detail.activeFlexibleWallets}',
              ),
              AdminInfoRow(
                label: AdminStrings.pendingMonthlyShort,
                value: '${detail.pendingMonthlyRequests}',
              ),
              AdminInfoRow(
                label: AdminStrings.pendingFlexibleShort,
                value: '${detail.pendingFlexibleRequests}',
              ),
              AdminInfoRow(
                label: AdminStrings.totalScans,
                value: '${detail.totalScans}',
              ),
            ],
          ),
          // An owner's memberships are shown only when there are some.
          if (!isOwner || detail.memberships.isNotEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(2, 4, 0, 10),
              child: Text(
                AdminStrings.sectionMemberships,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          if (detail.memberships.isEmpty)
            if (!isOwner)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: AdminEmptyView(message: AdminStrings.noMemberships),
              )
            else
              const SizedBox.shrink()
          else
            for (final membership in detail.memberships)
              _MembershipCard(
                membership: membership,
                busy: _busyKey == _key(membership),
                anyBusy: _busyKey != null,
                onBlock: () => _toggle(membership, block: true),
                onUnblock: () => _toggle(membership, block: false),
              ),
        ],
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  const _MembershipCard({
    required this.membership,
    required this.busy,
    required this.anyBusy,
    required this.onBlock,
    required this.onUnblock,
  });

  final AdminMembership membership;
  final bool busy;
  final bool anyBusy;
  final VoidCallback onBlock;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final m = membership;
    final kind = m.isMonthly ? AdminStrings.monthly : AdminStrings.flexible;
    final service = [
      m.serviceOfferedName,
      m.serviceTypeName,
    ].where((part) => part.isNotEmpty).join(' - ');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  m.messName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AdminStatusPill(m.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${m.foodTypeName} - $kind',
            style: const TextStyle(color: AppColors.textMuted),
          ),
          if (service.isNotEmpty)
            Text(
              service,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          if (m.packageTypeName.isNotEmpty)
            Text(
              m.packageTypeName,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          if (m.coinsLeft != null || m.endDate != null) ...[
            const SizedBox(height: 8),
            if (m.coinsLeft != null)
              AdminInfoRow(
                label: AdminStrings.coinsLeft,
                value: '${m.coinsLeft}',
              ),
            if (m.endDate != null)
              AdminInfoRow(
                label: AdminStrings.validTill,
                value: formatDate(m.endDate),
              ),
          ],
          if (m.canBlock || m.canUnblock) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: m.canBlock
                  ? OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                      ),
                      onPressed: anyBusy ? null : onBlock,
                      child: _label(AdminStrings.block),
                    )
                  : FilledButton(
                      onPressed: anyBusy ? null : onUnblock,
                      child: _label(AdminStrings.unblock),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _label(String text) => busy
      ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        )
      : Text(text);
}
