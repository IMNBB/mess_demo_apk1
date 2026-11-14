class Validators {
  const Validators._();

  // The same basic shape the backend accepts: something@something.something, no spaces.
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _namePattern = RegExp(r'^[A-Za-z]+(?: [A-Za-z]+)*$');

  // Account names (sign-up), same as the backend: Unicode letters and combining marks,
  // spaces, hyphen, the two apostrophes and dot; the first character must be a letter.
  static final RegExp _accountNamePattern = RegExp(
    r"^\p{L}[\p{L}\p{M} .\-'\u2019]*$",
    unicode: true,
  );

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

  /// Account name rules (sign-up): 1 to 100 characters after trimming, Unicode letters and
  /// combining marks (so Hindi and Marathi names work), spaces, hyphen, apostrophe and dot,
  /// starting with a letter. The customer form keeps using [name].
  static String? accountName({
    required String? value,
    required String requiredMessage,
    required String invalidMessage,
    required String longMessage,
  }) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return requiredMessage;
    }
    if (name.runes.length > 100) {
      return longMessage;
    }
    if (!_accountNamePattern.hasMatch(name)) {
      return invalidMessage;
    }
    return null;
  }

  /// Sign-in and sign-up email: trimmed, not empty, the basic shape the backend accepts and
  /// at most 255 characters. The server stays the judge (it lowercases and checks more).
  static String? email({
    required String? value,
    required String requiredMessage,
    required String invalidMessage,
  }) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return requiredMessage;
    }
    if (email.length > 255 || !_emailPattern.hasMatch(email)) {
      return invalidMessage;
    }
    return null;
  }

  /// Rules for SETTING a password (sign-up, change-password): the same as the backend.
  /// 8 to 20 characters with a letter, a digit (0-9), an uppercase letter and a special
  /// character (ASCII punctuation; a space does not count). The server still checks that
  /// the password is not a common one and does not contain your name or email.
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
    if (password.length < 8 || password.length > 20) {
      return shortMessage;
    }
    if (!RegExp(r'\p{L}', unicode: true).hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password) ||
        !RegExp(r'\p{Lu}', unicode: true).hasMatch(password) ||
        !RegExp(r'[!-/:-@\[-`{-~]').hasMatch(password)) {
      return weakMessage;
    }
    return null;
  }

  /// Sign-in only asks for a non-empty password: the server decides whether it is right
  /// (older passwords follow older rules).
  static String? passwordPresent({
    required String? value,
    required String requiredMessage,
  }) {
    if (value == null || value.isEmpty) {
      return requiredMessage;
    }
    return null;
  }
}
