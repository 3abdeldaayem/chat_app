import 'dart:io';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/repositories/profile_repo/profile_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepositoryImpl implements ProfileRepository{
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final SupabaseClient supabase = Supabase.instance.client;
  static const String profileImageBucket = 'Chat_profile_images';
 
  @override
  Future<String> uploadProfileImage({required String uid, required File imageFile}) async{
 final String imagePath = 'users/$uid/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';

   await supabase.storage.from(profileImageBucket).upload(imagePath, imageFile,fileOptions: const FileOptions(
      cacheControl: '3600',
      upsert: false,
      contentType: 'image/jpeg'
    ));

    final String imageUrl = supabase.storage.from(profileImageBucket).getPublicUrl(imagePath);
    return imageUrl;
}

  @override
  Future<void> updateCloudFirestoreProfile({required String uid, required Map<String, dynamic> data})async {
    await firestore.collection('users').doc(uid).update(data);
  }

  @override
  Future<void> updateLocalFirebaseAuthProfile({required firebase_auth.User currentUser, required Map<String, dynamic> data})async {
   if(data.containsKey('name')){
    await currentUser.updateDisplayName(data['name']);
   }
   if(data.containsKey('image')){
    await currentUser.updatePhotoURL(data['image']);
   }
  }

  @override
  Future<UserModel> fetchFreshProfile({required String uid}) async{
    final DocumentSnapshot<Map<String,dynamic>> userDoc =
    await firestore.collection('users').doc(uid).get();

    final Map<String,dynamic>? userData =userDoc.data();
  if(userData == null || !userDoc.exists){
        throw Exception('User data not found!!');
      }
    return UserModel.fromJson(userData);
  }

}