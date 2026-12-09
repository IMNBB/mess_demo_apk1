import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  // No one should be able to create an object from this class.
  const ApiConfig._();

  /// Optional override for any device: `--dart-define=API_BASE_URL=http://192.168.1.10:8000`.
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Android emulator reaches the host PC at 10.0.2.2; everything else uses loopback
  /// unless API_BASE_URL is given (for example a physical phone on the same Wi-Fi).
  static String get baseUrl {
    if (_override.isNotEmpty) {
      return _override.endsWith('/')
          ? _override.substring(0, _override.length - 1)
          : _override;
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }
    return Platform.isAndroid
        ?  'http://192.168.1.105:8000'
        : 'http://127.0.0.1:8000';
  }

  static Uri uri(String path) => Uri.parse('$baseUrl$path');
}
