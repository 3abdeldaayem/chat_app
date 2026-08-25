import 'dart:developer';

import 'package:chat_app/core/service/cache_helper.dart';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/repositories/auth_repo/auth_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';


class AuthRepositoryImpl implements AuthRepository{
final FirebaseAuth auth = FirebaseAuth.instance;
final FirebaseFirestore firestore = FirebaseFirestore.instance;

    @override
  Future<User> registerWithEmail({required String fullName, required String email, required String password})async {
      final UserCredential credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(), 
        password: password.trim()
        );
      
      final User? user = credential.user;
      if(user == null)throw Exception('user creation failed');
      
      await user.updateDisplayName(fullName.trim());
      await user.sendEmailVerification();
      
      final UserModel userModel = UserModel(
        email: email.trim(), 
        password: password.trim(), 
        name: fullName.trim(), 
        image:user.photoURL, 
        uid: user.uid
        );
      await saveUserData(userModel);
      return user;
    
  }
  
  @override
  Future<User> loginWithEmail({required String email, required String password}) async {
  final UserCredential credential = await auth.signInWithEmailAndPassword(
    email: email.trim(), 
    password: password.trim()
    );

  final User? loggedInUser = credential.user;

  if(loggedInUser == null)throw Exception('Login failed, Please try again!!');
    
  await loggedInUser.reload();

  final User? currentUser = auth.currentUser;

  if(currentUser == null)throw Exception('User not found, Please try again!!');

  if(!currentUser.emailVerified)throw Exception('This Email is not verified!!');

  final userModel = await fetchUserModelData(currentUser.uid); 

  await CacheHelper.saveUserModelData(userModel: userModel, userKey: 'user');

  return currentUser;
    
  }

bool isGoogleSignInInitialized = false;
Future<void> initializeGoogleSignIn() async{
  if(isGoogleSignInInitialized)return;

  await GoogleSignIn.instance.initialize(
    serverClientId: '192838690464-0a2i348dsbioguc6i10bmjnllq03r0hm.apps.googleusercontent.com',
  );
  isGoogleSignInInitialized = true;
}
  @override
  Future<User> loginWithGoogle() async{
 
    try {
      await initializeGoogleSignIn();
      
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();
      
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      
      final OAuthCredential googleCredential = GoogleAuthProvider.credential(idToken: googleAuth.idToken);
      
      final UserCredential userCredential = await auth.signInWithCredential(googleCredential);
      
      final User? user = userCredential.user;
      
      if(user == null)throw Exception('Google login failed, Please try again!!');
      
      final UserModel userModel = await getOrCreateGoogleUser(user);
      
      await CacheHelper.saveUserModelData(userModel: userModel, userKey: 'user');
         
         return user;
    }  catch (e) {
     log("Google Authentication Exception caught: $e");
    throw Exception('Login Failed: ${e.toString()}');
    }
  }

  @override
  Future<UserCredential> loginWithFacebook() async {
    try {
      final LoginResult loginResult = await FacebookAuth.instance.login();
      
      if (loginResult.status != LoginStatus.success || loginResult.accessToken == null) {
        throw Exception('Facebook login failed, Please try again!!');
      }
      
      final OAuthCredential facebookCredential =
          FacebookAuthProvider.credential(loginResult.accessToken!.tokenString);
      
      return auth.signInWithCredential(facebookCredential);
    } catch (e) {
      throw Exception('e.tostring');
    }

  }

  @override
  Future<UserCredential> loginWithApple() async {
    final appleProvider = AppleAuthProvider();
    if(kIsWeb){
      return auth.signInWithPopup(appleProvider);
    }else{
    return auth.signInWithProvider(appleProvider);
    }
  }

  @override
  Future<void> logout()  async{
    await GoogleSignIn.instance.signOut();
    await auth.signOut();
    await CacheHelper.clear();
  }

Future<void> saveUserData(UserModel userModel)async{
  try {
    await FirebaseFirestore.instance.collection('users').doc(userModel.uid).set(userModel.toJson(),SetOptions(merge: true));
  }  catch (e) {
    log(e.toString());
  }
}

Future<UserModel> fetchUserModelData(String uid) async {
  final DocumentSnapshot userDoc =
      await FirebaseFirestore.instance.collection('users').doc(uid).get();
  if (!userDoc.exists) throw Exception('User Data not found');
  final data = userDoc.data() as Map<String, dynamic>;

  String? image = data['image'];
  final currentPhoto = auth.currentUser?.photoURL;
  if ((image == null || image.isEmpty) && currentPhoto != null && currentPhoto.isNotEmpty) {
    image = currentPhoto;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({'image': image});
  }

  return UserModel(
    email: data['email'] ?? auth.currentUser?.email ?? '',
    password: data['password'] ?? '',
    name: data['name'] ?? auth.currentUser?.displayName ?? 'User',
    image: image,
    uid: uid,
  );
}

Future<UserModel> getOrCreateGoogleUser(User user) async {
  final DocumentReference userRef =
      FirebaseFirestore.instance.collection('users').doc(user.uid);
  final DocumentSnapshot userDoc = await userRef.get();

  String? image = user.photoURL;

  if (userDoc.exists) {
    final data = userDoc.data() as Map<String, dynamic>;
    if (data['image'] != null && data['image'].toString().isNotEmpty) {
      image = data['image'];
    } else if (user.photoURL != null && user.photoURL!.isNotEmpty) {
      await userRef.update({'image': user.photoURL});
    }
    return UserModel(
      email: data['email'] ?? user.email ?? '',
      password: data['password'] ?? '',
      name: data['name'] ?? user.displayName ?? '',
      image: image,
      uid: user.uid,
    );
  }

  final UserModel userModel = UserModel(
    email: user.email ?? '',
    password: '',
    name: user.displayName ?? '',
    image: image ?? '',
    uid: user.uid,
  );

  await userRef.set(userModel.toJson(), SetOptions(merge: true));
  return userModel;
}

  @override
  void setupPresence() {
    final currentUserId = auth.currentUser?.uid;
    if(currentUserId == null)return;

    final database = FirebaseDatabase.instance;
    final presenceRef = database.ref('precence/$currentUserId');
    final connectedRef = database.ref('info/connected');

    connectedRef.onValue.listen((event){
     final isConnected = event.snapshot.value as bool? ?? false;
     if(isConnected){
      presenceRef.onDisconnect().set({
        'status': 'offline',
        'last_seen': ServerValue.timestamp,
      }).then((_){
        presenceRef.set({
          'status': 'online',
        'last_seen': ServerValue.timestamp,
        });
        });
      }
    });
     }
    }
