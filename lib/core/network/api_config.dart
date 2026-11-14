import 'dart:io';

class ApiConfig {
  //np one should be able to create the object from this class
  const ApiConfig._();
  static final String baseUrl = Platform.isAndroid
      ? 'http://10.0.2.2:8000'
      : 'http:// 192.168.1.104:8000';
  //method signature 1) call in class directly 2) return type 3) name of the method
  static Uri uri(String path) {
    final url = '$baseUrl$path';

    print('🌐 API URL: $url');

    return Uri.parse('$baseUrl$path');
  }
}
