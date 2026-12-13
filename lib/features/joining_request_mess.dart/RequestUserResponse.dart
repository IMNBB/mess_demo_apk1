//

class RequestUserResponse {
  const RequestUserResponse({
    this.firstName,
    this.lastName,
    this.phone,
    this.hometown,
  });

  final String? firstName;
  final String? lastName;
  final String? phone;

  /// From the customer profile; null for a customer without a profile.
  final String? hometown;

  factory RequestUserResponse.fromJson(Map<String, dynamic> json) {
    return RequestUserResponse(
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phone: json['phone'] as String?,
      hometown: json['hometown'] as String?,
    );
  }

  String get fullName {
    final first = firstName?.trim() ?? '';
    final last = lastName?.trim() ?? '';

    final name = '$first $last'.trim();

    return name.isEmpty ? 'Unknown user' : name;
  }
}
