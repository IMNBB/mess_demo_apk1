class FlexiblePackageResponse {
  const FlexiblePackageResponse({
    required this.request_id,
    required this.status,
    required this.requested_at,
    required this.request_valid_till,
    required this.rejection_reason,
    required this.can_cancel_till,
  });

  final int request_id;
  final String status;
  final DateTime requested_at;
  final DateTime request_valid_till;
  final String rejection_reason;
  final DateTime can_cancel_till;

  factory FlexiblePackageResponse.fromJson(Map<String, dynamic> json) {
    return FlexiblePackageResponse(
      request_id: json['request_id'] as int,
      status: json['status'] as String,
      requested_at: DateTime.parse(json['requested_at'] as String),
      request_valid_till: DateTime.parse(json['request_valid_till'] as String),
      rejection_reason: json['rejection_reason'] as String,
      can_cancel_till: DateTime.parse(json['can_cancel_till'] as String),
    );
  }
}
