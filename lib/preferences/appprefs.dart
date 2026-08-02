import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences._();

  static final AppPreferences instance = AppPreferences._();

  SharedPreferences? _preferences;

  static const String keyHasSignedUp = 'hasSignedUp';
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyOnboardingStep = 'onboardingStep';
  static const String keyFirstName = 'firstName';
  static const String keyLastName = 'lastName';
  static const String keyEmail = 'email';
  static const String keySelectedLanguage = 'selectedLanguage';
  static const String keyUserId = 'userId';
  static const String keyUserRole = 'userRole';
  static const String keyNextScreen = 'nextScreen';
  static const String keyCustomerPhone = 'customerPhone';
  static const String keyCustomerHometown = 'customerHometown';
  static const String keyCustomerFavouriteDish = 'customerFavouriteDish';
  static const String keyCustomerBirthDate = 'customerBirthDate';
  static const String keyMessId = 'messId';
  static const String keyMessName = 'messName';
  static const String keyMessIsVerified = 'messIsVerified';
  static const String keyVerificationStatus = 'verificationStatus';
  static const String keyActiveMembershipCount = 'activeMembershipCount';
  static const String keyPendingRequestCount = 'pendingRequestCount';
  static const String keyPackageType = 'packageType';
  static const String keyOwnerDraftStep = 'ownerDraftStep';
  static const String keyCustomerFormCompleted = 'customerFormCompleted';

  Future<void> init() async {
    _preferences ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _store {
    final preferences = _preferences;
    if (preferences == null) {
      throw StateError('AppPreferences is not initialized. Call init() first.');
    }
    return preferences;
  }

  Future<bool> saveBool({required String key, required bool value}) {
    return _store.setBool(key, value);
  }

  bool? readBool({required String key, bool? defaultValue}) {
    return _store.getBool(key) ?? defaultValue;
  }

  Future<bool> saveString({required String key, required String value}) {
    return _store.setString(key, value);
  }

  String? readString({required String key, String? defaultValue}) {
    return _store.getString(key) ?? defaultValue;
  }

  Future<bool> saveInt({required String key, required int value}) {
    return _store.setInt(key, value);
  }

  int? readInt({required String key, int? defaultValue}) {
    return _store.getInt(key) ?? defaultValue;
  }

  Future<bool> remove(String key) {
    return _store.remove(key);
  }

  Future<bool> clear() {
    return _store.clear();
  }
}
