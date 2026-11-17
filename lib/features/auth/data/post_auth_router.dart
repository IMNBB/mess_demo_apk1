import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/features/auth/data/app_status_response.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_response.dart';

class PostAuthDestination {
  const PostAuthDestination(this.routeName, [this.arguments]);

  final String routeName;
  final Object? arguments;
}

/// The single place that decides which screen follows sign-up, sign-in or app start.
/// Admin accounts open the admin home; customers and owners are routed as before.
class PostAuthRouter {
  const PostAuthRouter._();

  /// Maps a backend `next_screen` name (`owner_dashboard`, `mess_rejected`, `mess_review`)
  /// to an existing route.
  static String routeForNextScreen(String nextScreen) {
    return switch (nextScreen) {
      'owner_dashboard' => RouteConstants.ownerDashboard,
      'mess_rejected' => RouteConstants.messRejected,
      _ => RouteConstants.messReview,
    };
  }

  static PostAuthDestination fromStartupFlags(
    LoginUser user,
    StartupFlags flags,
  ) {
    if (user.role == 'admin' || user.accountType == 'admin') {
      return const PostAuthDestination(RouteConstants.adminHome);
    }
    return _decide(
      isOwnerAccount: user.accountType == 'owner',
      hasOwnerDraft: flags.hasOwnerDraft,
      draftStep: flags.ownerDraftStep,
      hasMess: flags.hasMess,
      messVerificationStatus: flags.messVerificationStatus,
      customerFormCompleted: flags.customerFormCompleted,
      activeMembershipCount: flags.activeMembershipCount,
      pendingRequestCount: flags.pendingRequestCount,
    );
  }

  static PostAuthDestination fromAppStatus(AppStatusResponse status) {
    if (status.role == 'admin' || status.accountType == 'admin') {
      return const PostAuthDestination(RouteConstants.adminHome);
    }
    final accountType = status.accountType;
    return _decide(
      isOwnerAccount: accountType != null
          ? accountType == 'owner'
          : (status.hasOwnerDraft || status.hasMess),
      hasOwnerDraft: status.hasOwnerDraft,
      draftStep: status.draftStep,
      hasMess: status.hasMess,
      messVerificationStatus: status.messVerificationStatus,
      customerFormCompleted: status.customerProfileCompleted,
      activeMembershipCount: status.activeMembershipCount,
      pendingRequestCount: status.pendingRequestCount,
    );
  }

  static PostAuthDestination _decide({
    required bool isOwnerAccount,
    required bool hasOwnerDraft,
    required String? draftStep,
    required bool hasMess,
    required String? messVerificationStatus,
    required bool customerFormCompleted,
    required int activeMembershipCount,
    required int pendingRequestCount,
  }) {
    if (hasOwnerDraft) {
      return PostAuthDestination(
        RouteConstants.addMessForm,
        _draftStepIndex(draftStep),
      );
    }

    if (hasMess) {
      if (messVerificationStatus == 'verified') {
        return const PostAuthDestination(RouteConstants.ownerDashboard);
      }
      if (messVerificationStatus == 'rejected') {
        return const PostAuthDestination(RouteConstants.messRejected);
      }
      return const PostAuthDestination(RouteConstants.messReview);
    }

    if (isOwnerAccount) {
      // An owner account always has a draft or a mess; if neither exists, start the form.
      return const PostAuthDestination(RouteConstants.addMessForm, 0);
    }

    if (!customerFormCompleted) {
      return const PostAuthDestination(RouteConstants.customerForm);
    }
    if (activeMembershipCount > 0) {
      return const PostAuthDestination(RouteConstants.customerDashboard);
    }
    if (pendingRequestCount > 0) {
      return const PostAuthDestination(RouteConstants.joinRequestPending);
    }
    return const PostAuthDestination(RouteConstants.joinMessStart);
  }

  static int _draftStepIndex(String? step) {
    return switch (step) {
      'service_options' => 1,
      'timings' => 2,
      'packages' => 3,
      'review' => 4,
      _ => 0,
    };
  }
}
