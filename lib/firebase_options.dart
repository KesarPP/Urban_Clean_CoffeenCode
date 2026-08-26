import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_API_KEY_HERE',
    appId: '1:140465082012:web:5caca5bc71783b0041a759',
    messagingSenderId: '140465082012',
    projectId: 'e-waste-management-51bff',
    authDomain: 'e-waste-management-51bff.firebaseapp.com',
    storageBucket: 'e-waste-management-51bff.firebasestorage.app',
    measurementId: 'G-QF0JST029Z',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_API_KEY_HERE',
    appId: '1:140465082012:android:6f6c7708eb10786941a759', // This is a placeholder, usually different for Android
    messagingSenderId: '140465082012',
    projectId: 'e-waste-management-51bff',
    storageBucket: 'e-waste-management-51bff.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_API_KEY_HERE',
    appId: '1:140465082012:ios:d71590740a83159941a759', // This is a placeholder, usually different for iOS
    messagingSenderId: '140465082012',
    projectId: 'e-waste-management-51bff',
    storageBucket: 'e-waste-management-51bff.firebasestorage.app',
    iosBundleId: 'com.example.wasteManagement',
  );
}
