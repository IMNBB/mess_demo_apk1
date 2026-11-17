import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/secondary_button.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/auth/data/app_status_api.dart';
import 'package:mess_demo_apk1/features/auth/data/post_auth_router.dart';
import 'package:mess_demo_apk1/features/owner_status/data/resubmit_api.dart';

class MessRejectedScreen extends ConsumerStatefulWidget {
  const MessRejectedScreen({super.key});

  @override
  ConsumerState<MessRejectedScreen> createState() => _MessRejectedScreenState();
}

class _MessRejectedScreenState extends ConsumerState<MessRejectedScreen> {
  bool _loadingReason = true;
  String? _reason; // app-status owner_context.rejection_reason (only while rejected)
  String? _reasonError;
  bool _sending = false;
  String? _sendError;

  @override
  void initState() {
    super.initState();
    _loadReason();
  }

  AppLocalizations get _localizations =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  Future<void> _loadReason() async {
    setState(() {
      _loadingReason = true;
      _reasonError = null;
    });
    try {
      final status = await const AppStatusApiService().fetch();
      if (!mounted) return;
      setState(() {
        _reason = status.rejectionReason;
        _loadingReason = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _reasonError = apiErrorText(error, _localizations);
        _loadingReason = false;
      });
    }
  }

  Future<void> _edit() async {
    await Navigator.of(context).pushNamed(RouteConstants.editMess);
    if (mounted) _loadReason(); // back from editing: refresh the screen
  }

  Future<void> _resubmit() async {
    if (_sending) return; // the server is idempotent, this only avoids a second request
    setState(() {
      _sending = true;
      _sendError = null;
    });
    try {
      final result = await const ResubmitMessApiService().resubmit();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        PostAuthRouter.routeForNextScreen(result.nextScreen),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sendError = apiErrorText(error, _localizations);
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      showSignOut: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.report_problem_rounded,
                color: AppColors.danger,
                size: 36,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Mess verification rejected',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Reason',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            if (_loadingReason)
              const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (_reasonError != null) ...[
              Text(
                _reasonError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton(onPressed: _loadReason, child: const Text('Retry')),
            ] else
              Text(
                (_reason == null || _reason!.trim().isEmpty)
                    ? 'No reason was given.'
                    : _reason!,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
            const SizedBox(height: 28),
            if (_sendError != null) ...[
              Text(
                _sendError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 12),
            ],
            SecondaryButton(
              label: _localizations.text('editMess.editDetails'),
              icon: Icons.edit_rounded,
              onPressed: _sending ? null : _edit,
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: _sending ? 'Sending...' : 'Resubmit for review',
              icon: Icons.send_rounded,
              onPressed: _sending ? null : _resubmit,
            ),
          ],
        ),
      ),
    );
  }
}
