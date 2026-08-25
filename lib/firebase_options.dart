import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web platform is not configured.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // 🤖 Kept as a temporary placeholder (Update this later if you deploy to an Android emulator)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBFLpBRGGSho442XmaijMOatwrXRDw-euc',
    appId: '1:192838690464:android:placeholder',
    messagingSenderId: '192838690464',
    projectId: 'chat-app-d5aca',
    storageBucket: 'chat-app-d5aca.firebasestorage.app',
  );

  // 🍏 FIXED: Real, authenticated iOS credentials linked to your file properties
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBFLpBRGGSho442XmaijMOatwrXRDw-euc',
    appId: '1:192838690464:ios:317aa7aea94b39afca0bc5',
    messagingSenderId: '192838690464',
    projectId: 'chat-app-d5aca',
    storageBucket: 'chat-app-d5aca.firebasestorage.app',
    iosBundleId: 'com.example.chatApp',
  );
}
