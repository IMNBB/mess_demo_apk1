import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/admin_strings.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_api.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_mess.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_info.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_status_pill.dart';

/// Everything the server knows about one mess, with the Verify and Reject actions.
///
/// The screen opens with the row from the list and refreshes it from
/// `GET /verify/messes/{id}`. It pops with `true` after a successful action so the
/// list can reload.
class MessDetailScreen extends StatefulWidget {
  const MessDetailScreen({required this.mess, super.key});

  final AdminMess mess;

  @override
  State<MessDetailScreen> createState() => _MessDetailScreenState();
}

class _MessDetailScreenState extends State<MessDetailScreen> {
  late AdminMess _mess = widget.mess;
  bool _busy = false;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final latest = await const AdminMessApi().detail(widget.mess.messId);
      if (!mounted) return;
      setState(() {
        _mess = latest;
        _refreshError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _refreshError = AdminStrings.couldNotRefresh);
    }
  }

  String _errorText(Object error) =>
      error is ApiException ? error.message : AdminStrings.somethingWentWrong;

  /// Runs a verify or reject call: shows the server message and returns to the list.
  Future<void> _run(Future<String> Function() action) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final message = await action();
      messenger.showSnackBar(SnackBar(content: Text(message)));
      navigator.pop(true);
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(_errorText(error))));
      setState(() => _busy = false);
      // The mess may have changed meanwhile (for example 409): show the latest state.
      await _refresh();
    }
  }

  Future<void> _verify() async {
    final confirmed = await _confirm(
      title: AdminStrings.verifyTitle,
      message: AdminStrings.verifyMessage,
      label: AdminStrings.verify,
    );
    if (confirmed != true || !mounted) return;
    await _run(() => const AdminMessApi().verify(_mess.messId));
  }

  Future<void> _reject() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectReasonDialog(),
    );
    if (reason == null || !mounted) return;
    final confirmed = await _confirm(
      title: AdminStrings.rejectTitle,
      message: AdminStrings.rejectConfirmMessage,
      label: AdminStrings.reject,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    await _run(() => const AdminMessApi().reject(_mess.messId, reason));
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    required String label,
    bool destructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AdminStrings.cancel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(label),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mess = _mess;
    final showActions = mess.canVerify || mess.canReject;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          mess.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (_refreshError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _refreshError!,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            _statusCard(mess),
            _ownerCard(mess),
            _contactCard(mess),
            AdminSectionCard(
              title: AdminStrings.sectionDescription,
              children: [AdminBodyText(mess.description)],
            ),
            _namedCard(AdminStrings.sectionFoodTypes, mess.foodTypes),
            _namedCard(AdminStrings.sectionServices, mess.servicesOffered),
            _namedCard(AdminStrings.sectionServiceTypes, mess.serviceTypes),
            _timingsCard(mess),
            _offDaysCard(mess),
            _namedCard(AdminStrings.sectionPackages, mess.packageTypes),
            _monthlyCard(mess),
            _flexibleCard(mess),
            _comboCard(mess),
            _datesCard(mess),
          ],
        ),
      ),
      bottomNavigationBar: showActions
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    if (mess.canReject)
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            side: const BorderSide(color: AppColors.danger),
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: _busy ? null : _reject,
                          child: const Text(AdminStrings.reject),
                        ),
                      ),
                    if (mess.canReject && mess.canVerify)
                      const SizedBox(width: 12),
                    if (mess.canVerify)
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: _busy ? null : _verify,
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(AdminStrings.verify),
                        ),
                      ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _statusCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionStatus,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AdminStatusPill(mess.verificationStatus),
        ),
        if (mess.isRejected && (mess.rejectionReason ?? '').isNotEmpty) ...[
          const SizedBox(height: 8),
          AdminInfoRow(
            label: AdminStrings.rejectionReason,
            value: mess.rejectionReason!,
          ),
        ],
      ],
    );
  }

  Widget _ownerCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionOwner,
      children: [
        AdminInfoRow(label: AdminStrings.name, value: mess.ownerName ?? '-'),
        AdminInfoRow(label: AdminStrings.email, value: mess.ownerEmail ?? '-'),
      ],
    );
  }

  Widget _contactCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionContact,
      children: [
        AdminInfoRow(label: AdminStrings.address, value: mess.address),
        AdminInfoRow(label: AdminStrings.city, value: mess.city),
        AdminInfoRow(label: AdminStrings.pincode, value: '${mess.pincode}'),
        AdminInfoRow(label: AdminStrings.phone, value: mess.phone ?? '-'),
      ],
    );
  }

  Widget _namedCard(String title, List<AdminNamedItem> items) {
    return AdminSectionCard(
      title: title,
      children: items.isEmpty
          ? const [AdminBodyText(AdminStrings.none)]
          : [for (final item in items) AdminBodyText(item.name)],
    );
  }

  Widget _timingsCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionTimings,
      children: mess.timings.isEmpty
          ? const [AdminBodyText(AdminStrings.none)]
          : [
              for (final timing in mess.timings)
                AdminBodyText(
                  '${timing.foodTypeId == null ? 'All meals' : mess.foodTypeName(timing.foodTypeId!)}: '
                  '${formatClock(timing.startTime)} - ${formatClock(timing.endTime)}',
                ),
            ],
    );
  }

  Widget _offDaysCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionOffDays,
      children: mess.offDays.isEmpty
          ? const [AdminBodyText(AdminStrings.none)]
          : [
              for (final day in mess.offDays)
                AdminBodyText(
                  '${mess.foodTypeName(day.foodTypeId)}: ${humanize(day.offDay)}',
                ),
            ],
    );
  }

  Widget _monthlyCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionMonthly,
      children: mess.monthlyConfigs.isEmpty
          ? const [AdminBodyText(AdminStrings.none)]
          : [
              for (final config in mess.monthlyConfigs)
                AdminBodyText(
                  '${mess.packageTypeName(config.packageTypeId)} - '
                  '${mess.foodTypeName(config.foodTypeId)}: '
                  '${config.monthlyCoins} coins'
                  '${config.isCarryForward ? ', carry forward up to ${config.carryForwardPoints}' : ''}'
                  '${config.isExtendable ? ', ${config.extendedDays} extra days' : ''}'
                  '${config.isActive ? '' : ' (inactive)'}',
                ),
            ],
    );
  }

  Widget _flexibleCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionFlexible,
      children: mess.flexibleConfigs.isEmpty
          ? const [AdminBodyText(AdminStrings.none)]
          : [
              for (final config in mess.flexibleConfigs)
                AdminBodyText(
                  '${mess.packageTypeName(config.packageTypeId)} - '
                  '${mess.foodTypeName(config.foodTypeId)}'
                  '${config.isActive ? '' : ' (inactive)'}',
                ),
            ],
    );
  }

  Widget _comboCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionCombo,
      children: mess.comboConfigs.isEmpty
          ? const [AdminBodyText(AdminStrings.noCombos)]
          : [
              for (final config in mess.comboConfigs)
                AdminBodyText(
                  '${config.foodTypeIds.map(mess.foodTypeName).join(' + ')}: '
                  '${config.monthlyCoins} coins'
                  '${config.validityDays == null ? '' : ', ${config.validityDays} days'}'
                  '${config.isExtendable ? ', ${config.extendedDays} extra days' : ''}'
                  '${config.isCarryForward ? ', carry forward up to ${config.carryForwardPoints}' : ''}'
                  '${config.isActive ? '' : ' (inactive)'}',
                ),
            ],
    );
  }

  Widget _datesCard(AdminMess mess) {
    return AdminSectionCard(
      title: AdminStrings.sectionDates,
      children: [
        AdminInfoRow(
          label: AdminStrings.createdAt,
          value: formatDateTime(mess.createdAt),
        ),
        AdminInfoRow(
          label: AdminStrings.updatedAt,
          value: formatDateTime(mess.updatedAt),
        ),
        if (mess.verifiedAt != null)
          AdminInfoRow(
            label: AdminStrings.verifiedAt,
            value: formatDateTime(mess.verifiedAt),
          ),
        if (mess.rejectedAt != null)
          AdminInfoRow(
            label: AdminStrings.rejectedAt,
            value: formatDateTime(mess.rejectedAt),
          ),
      ],
    );
  }
}

/// Asks for the rejection reason (3 to 500 characters) and returns it, or null on cancel.
class _RejectReasonDialog extends StatefulWidget {
  const _RejectReasonDialog();

  @override
  State<_RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends State<_RejectReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final text = (value ?? '').trim();
    if (text.length < 3) {
      return AdminStrings.reasonTooShort;
    }
    if (text.length > 500) {
      return AdminStrings.reasonTooLong;
    }
    return null;
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AdminStrings.rejectTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AdminStrings.rejectHint),
            const SizedBox(height: 12),
            TextFormField(
              controller: _controller,
              autofocus: true,
              minLines: 2,
              maxLines: 5,
              maxLength: 500,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                labelText: AdminStrings.rejectReasonLabel,
              ),
              validator: _validate,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AdminStrings.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: _submit,
          child: const Text(AdminStrings.confirm),
        ),
      ],
    );
  }
}
