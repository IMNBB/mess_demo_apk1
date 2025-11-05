import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefencesHelper{
  static SharedPreferences ? _prefences;


//intialize the sharedpreferences
  static Future<void> init() async{
    _prefences = await SharedPreferences.getInstance();
  }

  //creation of the object
  static SharedPreferences get instance{
    if(_prefences == null){
      throw Exception("'SharedPreferences not initialized. Call init() first.'");

    }
    return _prefences!;
  }

  //String operation 
  static Future<bool> setString(String key , String value)async{
    return await instance.setString(key, value);
  }
  static String ? getString(String key ,{String ? defaultKey}){
    return instance.getString(key)??defaultKey;
  }
   static Future<bool> setBool(String key, bool value) async {
    return await instance.setBool(key, value);
  }

  static bool ? getBool(String key , {bool ? defaultKey}){
    return instance.getBool(key)??defaultKey;
  }

}

//how to use it
class AuthService{
  //declare the keys to store the name of the users
  static const String _firstname = "firstname";
  static const String _lastname = "lastname";
  static const String _isLoggedIn = "isLoggedIn";


  //how to save the data 
  static Future<bool> saveLoginData ({
required String firstname,
required  String lastname,
  }) async{
 await SharedPrefencesHelper.setString(_firstname , _firstname);
 await SharedPrefencesHelper.setString(_lastname, _lastname);
 return  SharedPrefencesHelper.setBool(_isLoggedIn , true);
  }

  //how to get the stored data we have saved
  static String ? getUsername(){
    return SharedPrefencesHelper.getString(_firstname);
  }
}