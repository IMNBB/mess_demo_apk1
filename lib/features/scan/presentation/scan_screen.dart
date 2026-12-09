import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/customer_shell/provider/customer_tab_provider.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/secondary_button.dart';
import 'package:mess_demo_apk1/features/customer_requests/presentation/request_card.dart';
import 'package:mess_demo_apk1/features/customer_requests/provider/my_requests_provider.dart';
import 'package:mess_demo_apk1/features/scan/data/scan_api.dart';
import 'package:mess_demo_apk1/features/wallets/provider/my_wallets_provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

enum _Phase { scanning, loading, success, refused, failed }

/// The customer's Scan screen: the camera with a frame, then (after the FIRST read, the
/// camera stops so one QR cannot fire twice) a loading state, and one of: the result
/// card, the server's refusal (Scan again / Close), or a network error (Retry / Close).
/// A 409 "Which meal?" answer asks the customer and scans again with the same text.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  _Phase _phase = _Phase.scanning;

  // Set at once on the first read, before anything async, so a second detection event
  // cannot start a second scan.
  bool _handled = false;
  bool _submitting = false;

  // The meal the customer picked in the 409 dialog: a Retry after a network failure
  // sends it again with the same scanned text.
  ScanChoice? _lastChoice;

  // Lifecycle: the camera was stopped because the app went inactive, or the app really
  // went to the background (paused / hidden). Only then does `resumed` start it again, so
  // a permission dialog or a refusal never causes repeated restarts.
  bool _stoppedByLifecycle = false;
  bool _wentToBackground = false;

  String _scannedText = '';
  ScanResult? _result;
  String _message = '';

  AppLocalizations get _l =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Releases the camera.
    unawaited(_controller.dispose());
    super.dispose();
  }

  /// The camera is released when the app leaves the screen (inactive, paused, hidden) and
  /// started again on resumed, only while the phase is scanning.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        if (state != AppLifecycleState.inactive) _wentToBackground = true;
        // Not while the permission dialog is up: nothing is running then.
        if (_phase == _Phase.scanning && _controller.value.isRunning) {
          _stoppedByLifecycle = true;
          unawaited(_controller.stop());
        }
      case AppLifecycleState.resumed:
        final restart = _stoppedByLifecycle || _wentToBackground;
        _stoppedByLifecycle = false;
        _wentToBackground = false;
        if (restart && _phase == _Phase.scanning && !_handled) {
          unawaited(_startCamera());
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _startCamera() async {
    try {
      await _controller.start();
    } catch (_) {
      // Already starting or running: the camera view shows its own state.
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || _phase != _Phase.scanning) return;
    String? text;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        text = raw;
        break;
      }
    }
    if (text == null) return;

    _handled = true;
    _scannedText = text;
    _lastChoice = null;
    unawaited(_controller.stop());
    unawaited(_submit());
  }

  Future<void> _submit({ScanChoice? choice}) async {
    if (_submitting) return;
    _submitting = true;
    _lastChoice = choice;
    setState(() => _phase = _Phase.loading);
    try {
      final result = await const ScanApiService().scan(
        _scannedText,
        choice: choice,
      );
      if (!mounted) return;
      // The wallets changed: the home, the lists and the details load again.
      ref.invalidate(customerHomeProvider);
      ref.invalidate(myWalletsProvider);
      ref.invalidate(walletRowProvider);
      ref.invalidate(walletScansProvider);
      setState(() {
        _result = result;
        _phase = _Phase.success;
      });
    } on ScanChoiceRequired catch (required) {
      _submitting = false;
      if (!mounted) return;
      final picked = await _askWhichMeal(required.choices);
      if (!mounted) return;
      if (picked == null) {
        // Dismissed without a choice: back to the camera (nothing was spent).
        await _scanAgain();
      } else {
        await _submit(choice: picked);
      }
      return;
    } catch (error) {
      if (!mounted) return;
      final l = _l;
      // 422: the text is not a MessWala QR (too short, too long or not a token).
      final notMessWalaQr = error is ApiException && error.statusCode == 422;
      final isRefusal =
          error is ApiException &&
          error is! NetworkException &&
          error is! SessionExpiredException &&
          (error.statusCode ?? 500) < 500;
      setState(() {
        _message = notMessWalaQr
            ? l.text('scan.notMessWalaQr')
            : apiErrorText(error, l);
        _phase = isRefusal ? _Phase.refused : _Phase.failed;
      });
    } finally {
      _submitting = false;
    }
  }

  Future<ScanChoice?> _askWhichMeal(List<ScanChoice> choices) {
    final l = _l;
    return showDialog<ScanChoice>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.text('scan.chooseTitle')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.text('scan.chooseBody')),
              const SizedBox(height: 8),
              for (final choice in choices)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    mealIconFor(choice.mealName),
                    color: AppColors.primary,
                  ),
                  title: Text(
                    choice.mealName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    // A wallet listed more than once (one entry per meal) is a combo.
                    choices
                                .where(
                                  (other) =>
                                      other.kind == choice.kind &&
                                      other.walletId == choice.walletId,
                                )
                                .length >
                            1
                        ? '${choice.serviceName} · ${l.text('combo.comboWallet')}'
                        : choice.serviceName,
                  ),
                  onTap: () => Navigator.of(dialogContext).pop(choice),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.text('scan.scanAgain')),
          ),
        ],
      ),
    );
  }

  Future<void> _scanAgain() async {
    setState(() {
      _handled = false;
      _lastChoice = null;
      _phase = _Phase.scanning;
    });
    await _startCamera();
  }

  void _retry() {
    // Same scanned text (and the same chosen meal), no new camera read.
    unawaited(_submit(choice: _lastChoice));
  }

  void _close() => Navigator.of(context).pop();

  void _openWallets() {
    // The wallets are the Wallets tab of the customer shell below this screen.
    ref.read(customerTabProvider.notifier).state = CustomerTab.wallets;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final scanning = _phase == _Phase.scanning;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _CameraProblem(
              permissionDenied:
                  error.errorCode == MobileScannerErrorCode.permissionDenied,
              l: l,
              onRetry: _startCamera,
            ),
          ),
          if (scanning) _Frame(instruction: l.text('scan.instruction')),
          if (!scanning) _panel(l),
          // Align gives the row loose height: without it the stack's tight size would
          // centre the back button vertically on the screen.
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    _RoundButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onTap: _close,
                    ),
                    const Spacer(),
                    if (scanning)
                      ValueListenableBuilder<MobileScannerState>(
                        valueListenable: _controller,
                        builder: (context, state, _) {
                          if (state.torchState == TorchState.unavailable) {
                            return const SizedBox.shrink();
                          }
                          final on = state.torchState == TorchState.on;
                          return _RoundButton(
                            icon: on
                                ? Icons.flash_on_rounded
                                : Icons.flash_off_rounded,
                            tooltip: l.text('scan.torch'),
                            onTap: () => unawaited(_controller.toggleTorch()),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel(AppLocalizations l) {
    final textTheme = Theme.of(context).textTheme;
    final Widget content;
    switch (_phase) {
      case _Phase.loading:
        content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 18),
            Text(
              l.text('scan.checking'),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );
      case _Phase.success:
        content = _successContent(l);
      case _Phase.refused:
        content = _problemContent(
          l,
          title: l.text('scan.refusedTitle'),
          primaryLabel: l.text('scan.scanAgain'),
          primaryIcon: Icons.qr_code_scanner_rounded,
          onPrimary: () => unawaited(_scanAgain()),
        );
      case _Phase.failed:
        content = _problemContent(
          l,
          title: l.text('scan.refusedTitle'),
          primaryLabel: l.text('common.retry'),
          primaryIcon: Icons.refresh_rounded,
          onPrimary: _retry,
        );
      case _Phase.scanning:
        content = const SizedBox.shrink();
    }
    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _successContent(AppLocalizations l) {
    final result = _result;
    final textTheme = Theme.of(context).textTheme;
    final daysLeft = result?.daysLeft;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 64,
          color: AppColors.primary,
        ),
        const SizedBox(height: 12),
        Text(
          l.text('scan.successTitle'),
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (result?.messName.isEmpty ?? true)
                    ? l.text('requests.unknownMess')
                    : result!.messName,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    mealIconFor(result?.mealName),
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result?.mealName ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l
                    .text('home.coinsLeft')
                    .replaceAll('{n}', '${result?.coinsLeft ?? 0}'),
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              if (daysLeft != null) ...[
                const SizedBox(height: 6),
                Text(
                  l.text('home.daysLeft').replaceAll('{n}', '$daysLeft'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: l.text('scan.done'),
          icon: Icons.check_rounded,
          onPressed: _close,
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          onPressed: _openWallets,
          icon: const Icon(Icons.account_balance_wallet_outlined),
          label: Text(l.text('wallets.myWallets')),
        ),
      ],
    );
  }

  Widget _problemContent(
    AppLocalizations l, {
    required String title,
    required String primaryLabel,
    required IconData primaryIcon,
    required VoidCallback onPrimary,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.error_outline_rounded,
          size: 64,
          color: AppColors.danger,
        ),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Text(
          _message,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(height: 1.4),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: primaryLabel,
          icon: primaryIcon,
          onPressed: onPrimary,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: l.text('scan.close'),
          icon: Icons.close_rounded,
          onPressed: _close,
        ),
      ],
    );
  }
}

/// A round button over the camera (back, flashlight).
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.card,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 22, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

/// The square frame in the middle of the camera and the instruction under it.
class _Frame extends StatelessWidget {
  const _Frame({required this.instruction});

  final String instruction;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Text(
                instruction,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the camera view shows when it cannot start: the permission was refused, or
/// another camera problem.
class _CameraProblem extends StatelessWidget {
  const _CameraProblem({
    required this.permissionDenied,
    required this.l,
    required this.onRetry,
  });

  final bool permissionDenied;
  final AppLocalizations l;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  permissionDenied
                      ? Icons.no_photography_outlined
                      : Icons.videocam_off_outlined,
                  size: 64,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 14),
                if (permissionDenied) ...[
                  Text(
                    l.text('scan.permissionTitle'),
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l.text('scan.permissionBody'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                ] else
                  Text(
                    l.text('scan.cameraError'),
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge,
                  ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: l.text('common.retry'),
                  icon: Icons.refresh_rounded,
                  onPressed: onRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
