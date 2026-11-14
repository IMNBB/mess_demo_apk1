class LoginResponse {
  const LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.user,
    required this.startupFlags,
  });

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final LoginUser user;
  final StartupFlags startupFlags;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: json['token_type'] as String,
      user: LoginUser.fromJson(json['user'] as Map<String, dynamic>),
      startupFlags: StartupFlags.fromJson(
        json['startup_flags'] as Map<String, dynamic>,
      ),
    );
  }
}

class LoginUser {
  const LoginUser({
    required this.userId,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.accountType = 'customer',
  });

  final int userId;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String accountType;

  factory LoginUser.fromJson(Map<String, dynamic> json) {
    return LoginUser(
      userId: json['user_id'] as int,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      role: json['role'] as String,
      accountType: json['account_type'] as String? ?? 'customer',
    );
  }
}

class StartupFlags {
  const StartupFlags({
    required this.customerFormCompleted,
    required this.hasOwnerDraft,
    required this.hasMess,
    required this.activeMembershipCount,
    required this.pendingRequestCount,
    this.ownerDraftId,
    this.ownerDraftStep,
    this.messId,
    this.messVerificationStatus,
  });

  final bool customerFormCompleted;
  final bool hasOwnerDraft;
  final int? ownerDraftId;
  final String? ownerDraftStep;
  final bool hasMess;
  final int? messId;
  final String? messVerificationStatus;
  final int activeMembershipCount;
  final int pendingRequestCount;

  factory StartupFlags.fromJson(Map<String, dynamic> json) {
    return StartupFlags(
      customerFormCompleted: json['customer_form_completed'] as bool? ?? false,
      hasOwnerDraft: json['has_owner_draft'] as bool? ?? false,
      ownerDraftId: json['mess_draft_id'] as int?,
      ownerDraftStep: json['owner_draft_step'] as String?,
      hasMess: json['has_mess'] as bool? ?? false,
      messId: json['mess_id'] as int?,
      messVerificationStatus: json['mess_verification_status'] as String?,
      activeMembershipCount: json['active_membership_count'] as int? ?? 0,
      pendingRequestCount: json['pending_request_count'] as int? ?? 0,
    );
  }
}
