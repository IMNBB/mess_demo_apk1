import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart'
    show formatDateTime;
import 'package:mess_demo_apk1/features/owner_qr/data/owner_qr.dart';
import 'package:mess_demo_apk1/features/owner_qr/provider/owner_qr_provider.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/future_provider.dart';

/// The owner's QR: the active QR picture, New QR and Revoke (each with a confirm
/// dialog), and the QR history with scan counts. The screen reads the QR with
/// `GET /qr/my-mess` (never creates); only 'Create your QR' makes one.
class OwnerQrScreen extends ConsumerStatefulWidget {
  const OwnerQrScreen({super.key, this.embedded = false});

  /// True when shown as the Mess QR tab of the owner shell (no back button, no own
  /// Scaffold).
  final bool embedded;

  @override
  ConsumerState<OwnerQrScreen> createState() => _OwnerQrScreenState();
}

class _OwnerQrScreenState extends ConsumerState<OwnerQrScreen> {
  AppLocalizations get _l =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  Future<void> _refresh() async {
    await Future.wait([
      ref.read(ownerQrProvider.notifier).load(),
      ref.read(ownerQrHistoryProvider.notifier).reload(),
    ]);
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _renew() async {
    final l = _l;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.text('ownerQr.newTitle')),
        content: Text(l.text('ownerQr.newBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.text('ownerQr.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.text('ownerQr.newConfirm')),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final done = await ref.read(ownerQrProvider.notifier).renew();
    if (mounted && done) _toast(l.text('ownerQr.renewedDone'));
  }

  Future<void> _revoke() async {
    final l = _l;
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _RevokeDialog(l: l),
    );
    // null = cancelled; an empty text = revoke without a reason.
    if (!mounted || reason == null) return;
    final done = await ref.read(ownerQrProvider.notifier).revoke(reason);
    if (mounted && done) _toast(l.text('ownerQr.revokedDone'));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final state = ref.watch(ownerQrProvider);
    final history = ref.watch(ownerQrHistoryProvider);
    // The mess name is optional: shown only when the owner home already loaded it.
    final messName = ref.watch(messDetailsFutureProvider).asData?.value.name;
    final qr = state.qr;

    return AppScaffold(
      showBackButton: !widget.embedded,
      embedded: widget.embedded,
      onRefresh: _refresh,
      child: Padding(
        padding: EdgeInsets.only(top: widget.embedded ? 4 : 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.text('ownerQr.title'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (messName != null && messName.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                messName,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  apiErrorText(state.error!, l),
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            _activePart(l, state, qr),
            const SizedBox(height: 24),
            Text(
              l.text('ownerQr.historyTitle'),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            _historyPart(l, history),
          ],
        ),
      ),
    );
  }

  Widget _activePart(AppLocalizations l, OwnerQrState state, OwnerQr? qr) {
    if (qr == null) {
      if (state.loading) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      // First time or after a revoke: one button that calls `POST /qr/my-mess`.
      return _Panel(
        child: Column(
          children: [
            const Icon(
              Icons.qr_code_2_rounded,
              size: 56,
              color: AppColors.primary,
            ),
            const SizedBox(height: 10),
            Text(
              l.text('ownerQr.createTitle'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              l.text('ownerQr.createBody'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: state.busy
                    ? null
                    : () => ref.read(ownerQrProvider.notifier).create(),
                icon: const Icon(Icons.add_rounded),
                label: Text(l.text('ownerQr.createTitle')),
              ),
            ),
          ],
        ),
      );
    }

    final busy = state.busy || state.loading;
    return _Panel(
      child: Column(
        children: [
          _QrPicture(
            base64Text: qr.imageBase64,
            errorText: l.text('ownerQr.imageError'),
          ),
          const SizedBox(height: 10),
          Text(
            l.text('ownerQr.hint'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          if (busy) const LinearProgressIndicator(),
          if (busy) const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy ? null : _renew,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.text('ownerQr.newQr')),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
              ),
              onPressed: busy ? null : _revoke,
              icon: const Icon(Icons.block_rounded),
              label: Text(l.text('ownerQr.revoke')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyPart(AppLocalizations l, OwnerQrHistoryState history) {
    final notifier = ref.read(ownerQrHistoryProvider.notifier);
    if (history.loading && history.items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 30),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (history.error != null && history.items.isEmpty) {
      return Column(
        children: [
          Text(apiErrorText(history.error!, l), textAlign: TextAlign.center),
          TextButton(
            onPressed: notifier.reload,
            child: Text(l.text('common.retry')),
          ),
        ],
      );
    }
    if (history.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          l.text('ownerQr.historyEmpty'),
          style: const TextStyle(color: AppColors.textMuted),
        ),
      );
    }
    return Column(
      children: [
        for (final item in history.items)
          _HistoryCard(key: ValueKey(item.qrCodeId), item: item, l: l),
        if (history.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              apiErrorText(history.error!, l),
              textAlign: TextAlign.center,
            ),
          ),
        if (history.hasMore)
          history.loadingMore
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                )
              : TextButton(
                  onPressed: notifier.loadMore,
                  child: Text(l.text('ownerQr.loadMore')),
                ),
      ],
    );
  }
}

/// The QR picture on a white square with a quiet border so cameras read it well. A
/// picture that cannot be decoded shows [errorText] instead of crashing.
class _QrPicture extends StatefulWidget {
  const _QrPicture({required this.base64Text, required this.errorText});

  final String? base64Text;
  final String errorText;

  @override
  State<_QrPicture> createState() => _QrPictureState();
}

class _QrPictureState extends State<_QrPicture> {
  Uint8List? _bytes;
  String? _decodedFrom;

  // Decoded once per new text, so a rebuild does not reload the picture.
  Uint8List? _decode(String? text) {
    if (text == _decodedFrom) return _bytes;
    _decodedFrom = text;
    try {
      final bytes = text == null ? null : base64Decode(text.trim());
      _bytes = bytes == null || bytes.isEmpty ? null : bytes;
    } catch (_) {
      _bytes = null;
    }
    return _bytes;
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _decode(widget.base64Text);
    final error = Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        widget.errorText,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.danger),
      ),
    );
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 320),
      // The white padding is the quiet zone around the code.
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: bytes == null
          ? error
          : AspectRatio(
              aspectRatio: 1,
              child: Image.memory(
                bytes,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                filterQuality: FilterQuality.none,
                errorBuilder: (_, _, _) => error,
              ),
            ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({super.key, required this.item, required this.l});

  final OwnerQrHistoryItem item;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final created = item.generatedAt;
    final reason = item.revokeReason;
    return _Panel(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.qr_code_2_rounded,
            color: item.isActive ? AppColors.primary : AppColors.textMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (created != null)
                  Text(
                    l
                        .text('ownerQr.created')
                        .replaceAll('{date}', formatDateTime(created)),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                const SizedBox(height: 3),
                Text(
                  l
                      .text('ownerQr.scans')
                      .replaceAll('{n}', '${item.scanCount}'),
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                if (reason != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    l.text('ownerQr.reason').replaceAll('{reason}', reason),
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: item.isActive
                  ? AppColors.primarySoft
                  : AppColors.dangerSoft,
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
            child: Text(
              l.text(item.isActive ? 'ownerQr.active' : 'ownerQr.revoked'),
              style: TextStyle(
                color: item.isActive ? AppColors.primary : AppColors.danger,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Revoke confirm with an optional reason. Pops the reason text (empty = none) on
/// confirm and null on cancel.
class _RevokeDialog extends StatefulWidget {
  const _RevokeDialog({required this.l});

  final AppLocalizations l;

  @override
  State<_RevokeDialog> createState() => _RevokeDialogState();
}

class _RevokeDialogState extends State<_RevokeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return AlertDialog(
      title: Text(l.text('ownerQr.revokeTitle')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.text('ownerQr.revokeBody')),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: l.text('ownerQr.revokeReason'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.text('ownerQr.cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l.text('ownerQr.revokeConfirm')),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.margin});

  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: child,
    );
  }
}
