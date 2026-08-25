import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:chat_app/core/service/cache_helper.dart';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/repositories/profile_repo/profile_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required this.profileRepository}) : super(ProfileInitial());

  final ProfileRepository profileRepository;
  final firebase_auth.FirebaseAuth auth = firebase_auth.FirebaseAuth.instance;
  final ImagePicker imagePicker = ImagePicker();

  File? selectedProfileImage;

  Future<void> pickProfileImage() async{

    try {
      final XFile? pickedImage = await imagePicker.pickImage(source: ImageSource.gallery);
      if(pickedImage == null)return;
      
      selectedProfileImage = File(pickedImage.path);
      emit(ProfileImagePicked(image: selectedProfileImage!));
    }catch (e) {
     log(e.toString());
     emit(ProfileUpdateError(message: 'Failed to pick image!!'));
    }
  }

  Future<void> updateProfile({required String name, File? imageFile}) async{
    try {
      emit(ProfileUpdateLoading());
      
      final firebase_auth.User? currentUser = auth.currentUser;
      
      if(currentUser == null){
        emit(ProfileUpdateError(message: 'User is not logged in!!'));
        return;
      }
      
      final Map<String,dynamic> updatedData = {};
      
      if(name.trim().isNotEmpty){
        updatedData['name'] = name.trim();
      }
      
      if(imageFile != null){
        final String imageUrl = await profileRepository.uploadProfileImage(imageFile: imageFile, uid: currentUser.uid);
        updatedData['image'] = imageUrl;
      }
      if(updatedData.isEmpty){
        emit(ProfileUpdateError(message: 'No data to update!!'));
        return;
      }
      await profileRepository.updateCloudFirestoreProfile(uid:currentUser.uid, data:updatedData);
      await profileRepository.updateLocalFirebaseAuthProfile(currentUser: currentUser, data: updatedData);
      
      final UserModel updatedUserModel = await profileRepository.fetchFreshProfile(uid: currentUser.uid);
      await CacheHelper.saveUserModelData(userModel: updatedUserModel, userKey: 'user');
      selectedProfileImage = null;
      emit(ProfileUpdateSuccess());
    } on StorageException catch (e) {
      emit(ProfileUpdateError(message: e.message));
    }on FirebaseException catch(e) {
      emit(ProfileUpdateError(message: e.message??'Firebase error!!'));
    }catch(e) {
      log(e.toString());
      emit(ProfileUpdateError(message: 'Failed to update profile!!'));
    }

  }
}
