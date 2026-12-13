/// The active QR of the mess: the answer of `POST /qr/my-mess` and
/// `POST /qr/my-mess/renew`. The picture only comes with these two answers.
class OwnerQr {
  const OwnerQr({
    required this.qrId,
    this.isActive = true,
    this.generatedAt,
    this.imageBase64,
  });

  final String qrId;
  final bool isActive;
  final DateTime? generatedAt;

  /// A PNG as base64 text (no `data:` prefix); null when the answer had none.
  final String? imageBase64;

  factory OwnerQr.fromJson(Map<String, dynamic> json) {
    final image = json['qr_image_base64'];
    return OwnerQr(
      qrId: json['qr_id'] as String,
      isActive: json['is_active'] as bool? ?? true,
      generatedAt: json['generated_at'] is String
          ? DateTime.tryParse(json['generated_at'] as String)
          : null,
      imageBase64: image is String && image.trim().isNotEmpty ? image : null,
    );
  }
}

/// One row of `GET /qr/my-mess/history` (no picture).
class OwnerQrHistoryItem {
  const OwnerQrHistoryItem({
    required this.qrCodeId,
    this.isActive = false,
    this.generatedAt,
    this.revokedAt,
    this.revokeReason,
    this.scanCount = 0,
  });

  final String qrCodeId;
  final bool isActive;
  final DateTime? generatedAt;
  final DateTime? revokedAt;
  final String? revokeReason;
  final int scanCount;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  factory OwnerQrHistoryItem.fromJson(Map<String, dynamic> json) {
    final count = json['scan_count'];
    final reason = json['revoke_reason'];
    return OwnerQrHistoryItem(
      qrCodeId: json['qr_code_id'] as String,
      isActive: json['is_active'] as bool? ?? false,
      generatedAt: _date(json['generated_at']),
      revokedAt: _date(json['revoked_at']),
      revokeReason: reason is String && reason.trim().isNotEmpty
          ? reason.trim()
          : null,
      scanCount: count is num ? count.toInt() : 0,
    );
  }
}
