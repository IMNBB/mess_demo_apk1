import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class DemoLoginProfile {
  const DemoLoginProfile({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.userId,
    required this.role,
    required this.nextScreen,
    this.messId,
    this.messName,
    this.isVerified,
    this.verificationStatus,
    this.activeMembershipCount = 0,
    this.pendingRequestCount = 0,
    this.packageType,
    this.formInitialStep,
  });

  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final int userId;
  final String role;
  final String nextScreen;
  final int? messId;
  final String? messName;
  final bool? isVerified;
  final String? verificationStatus;
  final int activeMembershipCount;
  final int pendingRequestCount;
  final String? packageType;
  final int? formInitialStep;

  static const List<DemoLoginProfile> profiles = [
    DemoLoginProfile(
      email: 'owner.draft@messwala.com',
      password: 'Password123',
      firstName: 'Suresh',
      lastName: 'Kale',
      userId: 100,
      role: 'customer',
      nextScreen: 'add_mess_timings',
      formInitialStep: 2,
    ),
    DemoLoginProfile(
      email: 'owner.draft2@messwala.com',
      password: 'Password123',
      firstName: 'Vikas',
      lastName: 'More',
      userId: 103,
      role: 'customer',
      nextScreen: 'add_mess_packages',
      formInitialStep: 3,
    ),
    DemoLoginProfile(
      email: 'owner.pending@messwala.com',
      password: 'Password123',
      firstName: 'Ganesh',
      lastName: 'Patil',
      userId: 101,
      role: 'customer',
      nextScreen: 'mess_review',
      messId: 501,
      messName: 'Ganesh Mess',
      isVerified: false,
      verificationStatus: 'pending',
    ),
    DemoLoginProfile(
      email: 'owner.verified@messwala.com',
      password: 'Password123',
      firstName: 'Meera',
      lastName: 'Joshi',
      userId: 102,
      role: 'mess_owner',
      nextScreen: 'owner_dashboard',
      messId: 502,
      messName: 'Meera Meals',
      isVerified: true,
      verificationStatus: 'verified',
    ),
    DemoLoginProfile(
      email: 'customer.pending@messwala.com',
      password: 'Password123',
      firstName: 'Amit',
      lastName: 'Jadhav',
      userId: 201,
      role: 'customer',
      nextScreen: 'join_request_pending',
      messId: 601,
      messName: 'Sai Mess',
      pendingRequestCount: 1,
      packageType: 'monthly',
    ),
    DemoLoginProfile(
      email: 'customer.active@messwala.com',
      password: 'Password123',
      firstName: 'Riya',
      lastName: 'Sharma',
      userId: 202,
      role: 'customer',
      nextScreen: 'customer_dashboard',
      messId: 602,
      messName: 'Annapurna Mess',
      activeMembershipCount: 1,
      pendingRequestCount: 1,
      packageType: 'monthly',
    ),
  ];

  static DemoLoginProfile? findByCredentials({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    for (final profile in profiles) {
      if (profile.email == normalizedEmail && profile.password == password) {
        return profile;
      }
    }
    return null;
  }

  String get routeName {
    return switch (nextScreen) {
      'customer_form' => RouteConstants.customerForm,
      'join_mess' => RouteConstants.joinMessStart,
      'add_mess_basic_details' ||
      'add_mess_service_options' ||
      'add_mess_timings' ||
      'add_mess_packages' ||
      'add_mess_review' => RouteConstants.addMessForm,
      'mess_review' => RouteConstants.messReview,
      'mess_rejected' => RouteConstants.messRejected,
      'owner_dashboard' => RouteConstants.ownerDashboard,
      'join_request_pending' => RouteConstants.joinRequestPending,
      'customer_dashboard' => RouteConstants.customerDashboard,
      _ => RouteConstants.businessChoice,
    };
  }

  Future<void> saveToPreferences() async {
    final prefs = AppPreferences.instance;

    await prefs.saveBool(key: AppPreferences.keyHasSignedUp, value: true);
    await prefs.saveBool(key: AppPreferences.keyIsLoggedIn, value: true);
    await prefs.saveString(key: AppPreferences.keyEmail, value: email);
    await prefs.saveString(key: AppPreferences.keyFirstName, value: firstName);
    await prefs.saveString(key: AppPreferences.keyLastName, value: lastName);
    await prefs.saveString(key: AppPreferences.keyUserRole, value: role);
    await prefs.saveString(
      key: AppPreferences.keyNextScreen,
      value: nextScreen,
    );
    await prefs.saveInt(key: AppPreferences.keyUserId, value: userId);
    if (formInitialStep != null) {
      await prefs.saveInt(
        key: AppPreferences.keyOwnerDraftStep,
        value: formInitialStep!,
      );
    }
    await prefs.saveInt(
      key: AppPreferences.keyActiveMembershipCount,
      value: activeMembershipCount,
    );
    await prefs.saveInt(
      key: AppPreferences.keyPendingRequestCount,
      value: pendingRequestCount,
    );

    if (messId != null) {
      await prefs.saveInt(key: AppPreferences.keyMessId, value: messId!);
    }
    if (messName != null) {
      await prefs.saveString(key: AppPreferences.keyMessName, value: messName!);
    }
    if (isVerified != null) {
      await prefs.saveBool(
        key: AppPreferences.keyMessIsVerified,
        value: isVerified!,
      );
    }
    if (verificationStatus != null) {
      await prefs.saveString(
        key: AppPreferences.keyVerificationStatus,
        value: verificationStatus!,
      );
    }
    if (packageType != null) {
      await prefs.saveString(
        key: AppPreferences.keyPackageType,
        value: packageType!,
      );
    }
  }
}
