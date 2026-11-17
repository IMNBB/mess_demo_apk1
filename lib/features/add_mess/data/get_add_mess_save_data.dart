// Parsed result of GET /messes/drafts (the owner's saved add-mess draft).
//
// Backend shape: {mess_draft_id, user_id, current_step, draft_status,
// draft_data: {basic_details|service_options|timings|packages: {is_submitted, data}}}.
class AddMessDraft {
  const AddMessDraft({
    required this.currentStep,
    required this.draftStatus,
    required this.basic,
    required this.serviceOptions,
    required this.timings,
    required this.packages,
  });

  final String currentStep;
  final String draftStatus;

  /// `data` of each step; empty when the step was never saved.
  final Map<String, dynamic> basic;
  final Map<String, dynamic> serviceOptions;
  final Map<String, dynamic> timings;
  final Map<String, dynamic> packages;

  factory AddMessDraft.fromJson(Map<String, dynamic> json) {
    final draftData = json['draft_data'];
    Map<String, dynamic> stepData(String step) {
      if (draftData is Map<String, dynamic>) {
        final entry = draftData[step];
        if (entry is Map<String, dynamic>) {
          final data = entry['data'];
          if (data is Map<String, dynamic>) {
            return data;
          }
        }
      }
      return const <String, dynamic>{};
    }

    return AddMessDraft(
      currentStep: json['current_step'] as String? ?? 'basic_details',
      draftStatus: json['draft_status'] as String? ?? 'draft',
      basic: stepData('basic_details'),
      serviceOptions: stepData('service_options'),
      timings: stepData('timings'),
      packages: stepData('packages'),
    );
  }
}

/// Parsed result of POST /messes/drafts/submit: {message, mess_id, next_screen}.
class AddMessSubmitResult {
  const AddMessSubmitResult({
    required this.message,
    required this.messId,
    required this.nextScreen,
  });

  final String message;
  final int? messId;

  /// Backend screen name: `mess_review`, `mess_rejected` or `owner_dashboard`.
  final String nextScreen;

  factory AddMessSubmitResult.fromJson(Map<String, dynamic> json) {
    return AddMessSubmitResult(
      message: json['message'] as String? ?? '',
      messId: json['mess_id'] as int?,
      nextScreen: json['next_screen'] as String? ?? 'mess_review',
    );
  }
}
