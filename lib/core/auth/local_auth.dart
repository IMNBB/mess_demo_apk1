class AuthSession {
  AuthSession._();
  //how to creat hte object of tje private constructor
  static final AuthSession instance = AuthSession._();
  String? accessToken;
  //getter whoch works like the function
  bool get isLoggedIn => accessToken != null;

  void setAccessToken(String token) {
    accessToken = token;
  }

  void clear() {
    accessToken = null;
  }
}
