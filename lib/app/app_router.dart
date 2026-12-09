import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/features/add_mess/presentation/screens/add_mess_form_screen.dart';
import 'package:mess_demo_apk1/features/add_mess/presentation/screens/add_mess_start_screen.dart';
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/features/admin/presentation/admin_home_screen.dart';
import 'package:mess_demo_apk1/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:mess_demo_apk1/features/auth/presentation/screens/startup_screen.dart';
import 'package:mess_demo_apk1/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:mess_demo_apk1/features/business_choice/presentation/screens/business_choice_screen.dart';
import 'package:mess_demo_apk1/features/customer_requests/presentation/my_requests_screen.dart';
import 'package:mess_demo_apk1/features/customer_form/presentation/screens/customer_form_screen.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/search_mess.dart';
import 'package:mess_demo_apk1/features/owner_qr/presentation/owner_qr_screen.dart';
import 'package:mess_demo_apk1/features/menu/presentation/owner_menu_screen.dart';
import 'package:mess_demo_apk1/features/scan/presentation/scan_screen.dart';
import 'package:mess_demo_apk1/features/wallets/presentation/my_wallets_screen.dart';
import 'package:mess_demo_apk1/features/wallets/presentation/wallet_detail_screen.dart';
import 'package:mess_demo_apk1/features/customer_shell/presentation/customer_shell_screen.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/screens/mess_rejected_screen.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/screens/mess_review_screen.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/screens/edit_mess_screen.dart';
import 'package:mess_demo_apk1/features/owner_shell/presentation/owner_shell_screen.dart';
import 'package:mess_demo_apk1/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class AppRouter {
  const AppRouter._();

  static bool get _isAdminSession =>
      AuthSession.instance.hasSession &&
      AppPreferences.instance.readString(key: AppPreferences.keyUserRole) ==
          'admin';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final addMessInitialStep = settings.arguments is int
        ? settings.arguments! as int
        : 0;

    final Widget screen = switch (settings.name) {
      RouteConstants.startup => const StartupScreen(),
      RouteConstants.welcome => const WelcomeScreen(),
      RouteConstants.signIn => SignInScreen(
        notice: settings.arguments is String
            ? settings.arguments! as String
            : null,
      ),
      RouteConstants.signUp => const SignUpScreen(),
      RouteConstants.businessChoice => const BusinessChoiceScreen(),
      RouteConstants.addMessStart => const AddMessStartScreen(),
      RouteConstants.addMessForm => AddMessFormScreen(
        initialStep: addMessInitialStep,
      ),
      RouteConstants.customerForm => CustomerFormScreen(
        opensFromApp: settings.arguments == true,
      ),
      RouteConstants.joinMessStart => const JoinMessStartScreen(),
      RouteConstants.messReview => const MessReviewScreen(),
      RouteConstants.messRejected => const MessRejectedScreen(),
      RouteConstants.ownerDashboard => const OwnerShellScreen(),
      RouteConstants.editMess => EditMessScreen(
        section: settings.arguments is EditSection
            ? settings.arguments! as EditSection
            : EditSection.basic,
      ),
      RouteConstants.joinRequestPending => const CustomerShellScreen(),
      RouteConstants.customerDashboard => const CustomerShellScreen(),
      RouteConstants.myRequests => const MyRequestsScreen(),
      RouteConstants.ownerQr => const OwnerQrScreen(),
      RouteConstants.ownerMenu => const OwnerMenuScreen(),
      RouteConstants.scan => const ScanScreen(),
      RouteConstants.myWallets => const MyWalletsScreen(),
      // Without its argument the detail has nothing to show: the list instead.
      RouteConstants.walletDetail =>
        settings.arguments is WalletDetailArgs
            ? WalletDetailScreen(args: settings.arguments! as WalletDetailArgs)
            : const MyWalletsScreen(),
      // Only an admin session may open the admin home; anyone else is sent through the
      // startup screen, which opens the screen that belongs to their own account.
      RouteConstants.adminHome => _isAdminSession
          ? const AdminHomeScreen()
          : const StartupScreen(),
      _ => const WelcomeScreen(),
    };

    return MaterialPageRoute<void>(builder: (_) => screen, settings: settings);
  }
}
