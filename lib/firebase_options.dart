import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is not supported');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('This platform is not supported');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA4lCpqVatpAisu2TRLgkBbkxiB0SZ7mog',
    appId: '1:97453305723:android:1defbe1c1b99c69a2557de',
    messagingSenderId: '97453305723',
    projectId: 'unicycle-28fce',
    storageBucket: 'unicycle-28fce.firebasestorage.app',
  );
}