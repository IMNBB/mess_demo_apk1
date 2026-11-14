class PackageRequestResponse {
  const PackageRequestResponse({
    required this.requestId,
    required this.status,
    required this.requestedAt,
    required this.requestValidTill,
    this.rejectionReason,
    this.canCancelTill,
  });

  final int requestId;
  final String status;
  final DateTime requestedAt;
  final DateTime requestValidTill;
  final String? rejectionReason;
  final DateTime? canCancelTill;

  factory PackageRequestResponse.fromJson(Map<String, dynamic> j) =>
      PackageRequestResponse(
        requestId: j['request_id'] as int,
        status: j['status'] as String,
        requestedAt: DateTime.parse(j['requested_at'] as String),
        requestValidTill: DateTime.parse(j['request_valid_till'] as String),
        rejectionReason: j['rejection_reason'] as String?,
        canCancelTill: j['can_cancel_till'] == null
            ? null
            : DateTime.parse(j['can_cancel_till'] as String),
      );
}
