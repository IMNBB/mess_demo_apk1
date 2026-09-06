// class MonthlyPackageResponse {
//   const MonthlyPackageResponse({
//     required this.request_id,
//     required this.status,
//     required this.requested_at,
//     required this.request_valid_till,
//     required this.rejection_reason,
//     required this.can_cancel_till,
//   });

//   final int request_id;
//   final String status;
//   final DateTime requested_at;
//   final DateTime request_valid_till;
//   final String rejection_reason;
//   final DateTime can_cancel_till;

//   factory MonthlyPackageResponse.fromJson(Map<String, dynamic> json) {
//     return MonthlyPackageResponse(
//       request_id: json['request_id'] as int,
//       status: json['status'] as String,
//       requested_at: DateTime.parse(json['requested_at'] as String),
//       request_valid_till: DateTime.parse(json['request_valid_till'] as String),
//       rejection_reason: json['rejection_reason'] as String,
//       can_cancel_till: DateTime.parse(json['can_cancel_till'] as String),
//     );
//   }
// }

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
