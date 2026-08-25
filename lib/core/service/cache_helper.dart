import 'dart:convert';

import 'package:chat_app/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static SharedPreferences? sharedPreferences;

  static Future<void> init() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  static Future<void> saveUserModelData({
    required UserModel userModel,
    required String userKey
  })async{
    sharedPreferences ??= await SharedPreferences.getInstance();
    final String userJson = jsonEncode(userModel.toJson());
    await sharedPreferences!.setString(userKey, userJson);
  }

  static UserModel? getUserModelData({required String userKey}){
final String? userJson = sharedPreferences!.getString(userKey);
if(userJson == null){
  return null;
}
final Map<String,dynamic> user = jsonDecode(userJson);
return UserModel.fromJson(user);
  }

  static Future<void> clear() async{
  await  sharedPreferences!.clear();
  }
}
