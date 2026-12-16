import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyReplaceWithYourWebApiKey',
    appId: '1:000000000000:web:00000000000000',
    messagingSenderId: '000000000000',
    projectId: 'roommates-6438c',
    authDomain: 'roommates-6438c.firebaseapp.com',
    storageBucket: 'roommates-6438c.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyReplaceWithYourAndroidApiKey',
    appId: '1:000000000000:android:00000000000000',
    messagingSenderId: '000000000000',
    projectId: 'roommates-6438c',
    storageBucket: 'roommates-6438c.appspot.com',
  );
}
