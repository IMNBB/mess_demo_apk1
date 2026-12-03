import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/auth/presentation/sign_out_action.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.child,
    this.showBackButton = false,
    this.showSignOut = false,
    this.onRefresh,
    this.embedded = false,
    super.key,
  });

  final Widget child;

  /// True when the screen body is shown inside another Scaffold (a tab of the customer
  /// shell): no second Scaffold is built and extra room is left at the bottom for the
  /// floating Scan button.
  final bool embedded;
  final bool showBackButton;

  /// Shows a "Sign out" button in the top-right corner (for signed-in screens).
  final bool showSignOut;

  /// When set, the screen supports pull to refresh and calls this.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final contentPadding = EdgeInsets.fromLTRB(20, 28, 20, embedded ? 96 : 24);
    final body = SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: onRefresh == null
                  ? SingleChildScrollView(
                      padding: contentPadding,
                      child: child,
                    )
                  : RefreshIndicator(
                      onRefresh: onRefresh!,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: contentPadding,
                        child: child,
                      ),
                    ),
            ),
            if (showBackButton)
              Positioned(
                left: 12,
                top: 8,
                child: Material(
                  color: AppColors.card,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.border),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            if (showSignOut)
              Positioned(
                right: 12,
                top: 8,
                child: Consumer(
                  builder: (context, ref, _) {
                    final label = AppLocalizations(
                      ref.watch(selectedLanguageProvider),
                    ).text('auth.signOut');
                    return Tooltip(
                      message: label,
                      child: Material(
                        color: AppColors.card,
                        shape: const CircleBorder(
                          side: BorderSide(color: AppColors.border),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => signOutAndExit(context),
                          child: Semantics(
                            button: true,
                            label: label,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.logout_rounded,
                                size: 22,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      );
    return embedded ? body : Scaffold(body: body);
  }
}
