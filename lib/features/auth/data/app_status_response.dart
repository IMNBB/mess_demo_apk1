/// Parsed `GET /auth/app-status` answer (only what the app needs to choose a screen).
class AppStatusResponse {
  const AppStatusResponse({
    required this.role,
    this.accountType,
    this.draftStep,
    this.hasOwnerDraft = false,
    this.hasMess = false,
    this.messVerificationStatus,
    this.rejectionReason,
    this.customerProfileCompleted = false,
    this.activeMembershipCount = 0,
    this.pendingRequestCount = 0,
  });

  final String role;

  /// `customer`, `owner` or `admin` as stored by the server; null when an older server
  /// does not send it (the router then falls back to guessing from the draft / mess).
  final String? accountType;
  final bool hasOwnerDraft;
  final String? draftStep;
  final bool hasMess;
  final String? messVerificationStatus;

  /// `owner_context.rejection_reason`: set only while the mess is rejected.
  final String? rejectionReason;
  final bool customerProfileCompleted;
  final int activeMembershipCount;
  final int pendingRequestCount;

  factory AppStatusResponse.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? const {};
    final draft = json['owner_draft_context'] as Map<String, dynamic>?;
    final owner = json['owner_context'] as Map<String, dynamic>?;
    final customer = json['customer_context'] as Map<String, dynamic>?;

    return AppStatusResponse(
      role: user['role'] as String? ?? 'customer',
      accountType: user['account_type'] as String?,
      hasOwnerDraft: draft != null,
      draftStep: draft?['current_step'] as String?,
      hasMess: owner != null,
      messVerificationStatus: owner?['verification_status'] as String?,
      rejectionReason: owner?['rejection_reason'] as String?,
      customerProfileCompleted:
          customer?['profile_completed'] as bool? ?? false,
      activeMembershipCount:
          (customer?['active_memberships'] as List<dynamic>?)?.length ?? 0,
      pendingRequestCount:
          (customer?['pending_requests'] as List<dynamic>?)?.length ?? 0,
    );
  }
}
