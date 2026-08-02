class Validators {
  const Validators._();

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _namePattern = RegExp(r'^[A-Za-z]+(?: [A-Za-z]+)*$');

  static String? name({
    required String? value,
    required String requiredMessage,
    required String invalidMessage,
    required String shortMessage,
  }) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return requiredMessage;
    }
    if (name.length < 2) {
      return shortMessage;
    }
    if (!_namePattern.hasMatch(name)) {
      return invalidMessage;
    }
    return null;
  }

  static String? email({
    required String? value,
    required String requiredMessage,
    required String invalidMessage,
  }) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return requiredMessage;
    }
    if (!_emailPattern.hasMatch(email)) {
      return invalidMessage;
    }
    final localPart = email.split('@').first;
    if (!RegExp(r'[A-Za-z]').hasMatch(localPart)) {
      return invalidMessage;
    }
    return null;
  }

  static String? password({
    required String? value,
    required String requiredMessage,
    required String shortMessage,
    required String weakMessage,
  }) {
    final password = value ?? '';
    if (password.isEmpty) {
      return requiredMessage;
    }
    if (password.length < 8) {
      return shortMessage;
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password)) {
      return weakMessage;
    }
    return null;
  }
}
