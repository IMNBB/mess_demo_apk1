class ApiConfig {
  //np one should be able to create the object from this class
  const ApiConfig._();
  static const String baseUrl = 'http://10.0.2.2:8000';
  //method signature 1) call in class directly 2) return type 3) name of the method
  static Uri uri(String path) {
    return Uri.parse('$baseUrl$path');
  }
}
