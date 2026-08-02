class SignUpResponse {
  const SignUpResponse({
    required this.message,
    required this.userId,
    required this.accountType,
    required this.nextScreen,
    this.draftId,
  });

  final String message;
  final int userId;
  final String accountType;
  final String nextScreen;
  final int? draftId;

  factory SignUpResponse.fromJson(Map<String, dynamic> json) {
    return SignUpResponse(
      message: json['message'] as String? ?? '',
      userId: json['user_id'] as int,
      accountType: json['account_type'] as String? ?? 'customer',
      nextScreen: json['next_screen'] as String? ?? 'customer_form',
      draftId: json['draft_id'] as int?,
    );
  }
}
