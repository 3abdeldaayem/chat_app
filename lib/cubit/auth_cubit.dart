import 'package:bloc/bloc.dart';
import 'package:chat_app/repositories/auth_repo/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.authRepository}) : super(AuthInitial());
final AuthRepository authRepository;

  Future<void> registerWithEmailAndPassword({
  required String fullName,
  required String email,
  required String password,
  }) async{
    try {
      emit(AuthLoading());

      final User user = await authRepository.registerWithEmail(
        fullName: fullName, 
        email: email, 
        password: password);
    
        emit(AuthSuccess(user: user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(message: firebaseErrorMessage(e.code)));
    }catch (e){
      emit(AuthError(message: e.toString()));
    }
  }
  
  Future<void> loginWithEmailAndPassword({
  required String email,
  required String password,
})async {
  try{
  emit(AuthLoading());

  final User user = await authRepository.loginWithEmail(
    email: email, 
    password: password);

  emit(AuthSuccess(user: user));
  }on FirebaseAuthException catch(e){
    emit(AuthError(message: firebaseErrorMessage(e.code)));
  }catch (e){
    emit(AuthError(message:'Something went wrong:${e.toString()}'));
  }
}

  Future<void> loginWithGoogle()async{
  try {
    emit(AuthLoading());
    
    final User user = await authRepository.loginWithGoogle();
    
    emit(AuthSuccess(user: user));
  } on FirebaseAuthException catch (e) {
    emit(AuthError(message: firebaseErrorMessage(e.code)));
  }catch(e){
    emit(AuthError(message: 'Google login failed, Plese try again!!'));
  }
}

  Future<void> signOut() async{
  try {
    emit(AuthLoading());
    
    await authRepository.logout();

    emit(AuthInitial());
  } on FirebaseAuthException catch (e) {
    emit(AuthError(message: firebaseErrorMessage(e.code)));
  }catch(e){
    emit(AuthError(message: 'Sign out failed, Please try again!!'));
  }
}

String firebaseErrorMessage(String code) {
  switch (code) {
    case 'weak-password':
      return 'The Password is too weak.';
    case 'email-already-in-use':
      return 'This Email is Already Registered.';
    case 'invalid-email':
      return 'Invalid Email Address.';
    case 'user-not-found':
      return 'No User Found With This Email.';
    case 'wrong-password':
      return 'Wrong Password.';
    case 'invalid-credential':
      return 'Invalid Email or Password.';
    case 'network-request-failed':
      return 'No Network Connection.';
    case 'account-exist-with-different-credential':
      return 'This Email is Already Used with another Login Method.';
    default:
      return 'Authentication failed. Pease Try Again!!';
  }
}

}