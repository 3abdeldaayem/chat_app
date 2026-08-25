import 'dart:io';
import 'package:chat_app/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

abstract class ProfileRepository {
  Future<String> uploadProfileImage({required String uid,required File imageFile});
  Future<void> updateCloudFirestoreProfile({required String uid,required Map<String,dynamic> data});
  Future<void> updateLocalFirebaseAuthProfile({required firebase_auth.User currentUser,required Map<String,dynamic> data});
  Future<UserModel> fetchFreshProfile({required String uid});
}