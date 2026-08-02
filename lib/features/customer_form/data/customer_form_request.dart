// Request model for POST /customer/customer_form.
class CustomerFormRequest {
  const CustomerFormRequest({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.hometown,
    required this.favouriteDish,
    required this.birthDate,
  });

  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String hometown;
  final String favouriteDish;

  /// Backend expects yyyy-MM-dd.
  final String birthDate;

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'phone_number': phoneNumber,
      'hometown': hometown,
      'favourite_dish': favouriteDish,
      'birth_date': birthDate,
    };
  }
}
