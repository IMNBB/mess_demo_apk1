import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/auth/data/app_status_api.dart';
import 'package:mess_demo_apk1/features/auth/data/auth_flow.dart';
import 'package:mess_demo_apk1/features/auth/data/post_auth_router.dart';

/// First screen of the app. Without a stored session it opens the welcome screen. With a
/// stored session it asks the server for the account status (the session is refreshed
/// silently if the access token expired) and opens the right screen: automatic sign-in.
class StartupScreen extends ConsumerStatefulWidget {
  const StartupScreen({super.key});

  @override
  ConsumerState<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends ConsumerState<StartupScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!AuthSession.instance.hasSession) {
      _open(RouteConstants.welcome);
      return;
    }

    setState(() => _error = null);
    final localizations = AppLocalizations(ref.read(selectedLanguageProvider));
    final container = ProviderScope.containerOf(context, listen: false);

    try {
      final status = await const AppStatusApiService().fetch();
      final destination = PostAuthRouter.fromAppStatus(status);
      if (destination == null) {
        // Admin accounts have no screens in the mobile app.
        await AuthFlow.signOut(container: container);
        _open(RouteConstants.welcome);
        return;
      }
      _open(destination.routeName, destination.arguments);
    } on SessionExpiredException catch (error) {
      // The session ended (refresh failed): the app shell also reacts to this event.
      _open(RouteConstants.signIn, apiErrorText(error, localizations));
    } on NetworkException catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorText(error, localizations));
    } on ApiException catch (error) {
      if (error.statusCode == 403) {
        // For example a locked account: the stored session cannot be used.
        await AuthFlow.clearLocalSession(container: container);
        _open(RouteConstants.signIn, error.message);
        return;
      }
      if (!mounted) return;
      setState(() => _error = apiErrorText(error, localizations));
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorText(error, localizations));
    }
  }

  void _open(String routeName, [Object? arguments]) {
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(ref.watch(selectedLanguageProvider));

    return AppScaffold(
      child: Padding(
        padding: const EdgeInsets.only(top: 120),
        child: _error == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: localizations.text('common.retry'),
                    icon: Icons.refresh_rounded,
                    onPressed: _start,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () async {
                      // Same flow as the sign-out button: local session cleared at
                      // once, the server logout runs in the background.
                      await AuthFlow.signOut(
                        container: ProviderScope.containerOf(
                          context,
                          listen: false,
                        ),
                      );
                      _open(RouteConstants.signIn);
                    },
                    child: Text(localizations.text('auth.signInButton')),
                  ),
                ],
              ),
      ),
    );
  }
}
