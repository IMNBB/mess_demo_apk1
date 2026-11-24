/// The saved profile, parsed from `GET /customers/profile` (also the answer of POST/PATCH).
class CustomerProfile {
  const CustomerProfile({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.hometown,
    required this.favouriteDish,
    required this.birthDate,
  });

  final String firstName;
  final String lastName;
  final String phone;
  final String hometown;
  final String favouriteDish;

  /// `yyyy-MM-dd`.
  final String birthDate;

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    return CustomerProfile(
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      phone: json['phone'] as String,
      hometown: json['hometown'] as String,
      favouriteDish: json['favourite_dish'] as String,
      birthDate: json['birth_date'] as String,
    );
  }
}
