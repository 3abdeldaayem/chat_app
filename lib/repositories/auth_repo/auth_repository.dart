import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Future<User> registerWithEmail({required String fullName,required String email,required String password});
  Future<User> loginWithEmail({required String email,required String password});
  Future<User> loginWithGoogle();
  Future<UserCredential> loginWithFacebook();
  Future<UserCredential> loginWithApple();
  Future<void> logout();
  void setupPresence();
}