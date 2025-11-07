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
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAfi0-FMJx8LwRIzgmDpGoYrKK82RVZjUE',
    authDomain: 'match-game-58442.firebaseapp.com',
    projectId: 'match-game-58442',
    storageBucket: 'match-game-58442.firebasestorage.app',
    messagingSenderId: '522711874971',
    appId: '1:522711874971:web:55b0525305dca1b107f53e',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAfi0-FMJx8LwRIzgmDpGoYrKK82RVZjUE',
    appId: '1:522711874971:android:55b0525305dca1b107f53e',
    messagingSenderId: '522711874971',
    projectId: 'match-game-58442',
    storageBucket: 'match-game-58442.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAfi0-FMJx8LwRIzgmDpGoYrKK82RVZjUE',
    authDomain: 'match-game-58442.firebaseapp.com',
    projectId: 'match-game-58442',
    storageBucket: 'match-game-58442.firebasestorage.app',
    messagingSenderId: '522711874971',
    appId: '1:522711874971:ios:PLACEHOLDER',
    iosBundleId: 'com.example.matchGame',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAfi0-FMJx8LwRIzgmDpGoYrKK82RVZjUE',
    authDomain: 'match-game-58442.firebaseapp.com',
    projectId: 'match-game-58442',
    storageBucket: 'match-game-58442.firebasestorage.app',
    messagingSenderId: '522711874971',
    appId: '1:522711874971:macos:PLACEHOLDER',
    iosBundleId: 'com.example.matchGame',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAfi0-FMJx8LwRIzgmDpGoYrKK82RVZjUE',
    authDomain: 'match-game-58442.firebaseapp.com',
    projectId: 'match-game-58442',
    storageBucket: 'match-game-58442.firebasestorage.app',
    messagingSenderId: '522711874971',
    appId: '1:522711874971:windows:PLACEHOLDER',
  );
}
