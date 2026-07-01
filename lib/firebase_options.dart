import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDuByRv9PGmIF2M9-WasQ6K_DQuMj230fo',
    appId: '1:988508018391:android:82e4fb4eb23f39cd1fc292',
    messagingSenderId: '988508018391',
    projectId: 'ecoroutemadrid',
    storageBucket: 'ecoroutemadrid.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDuByRv9PGmIF2M9-WasQ6K_DQuMj230fo',
    appId: '1:988508018391:ios:41e0e6f3e222dddb1fc292',
    messagingSenderId: '988508018391',
    projectId: 'ecoroutemadrid',
    storageBucket: 'ecoroutemadrid.firebasestorage.app',
    iosBundleId: 'com.ecoroute.madrid',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDuByRv9PGmIF2M9-WasQ6K_DQuMj230fo',
    appId: '1:988508018391:ios:41e0e6f3e222dddb1fc292',
    messagingSenderId: '988508018391',
    projectId: 'ecoroutemadrid',
    storageBucket: 'ecoroutemadrid.firebasestorage.app',
    iosBundleId: 'com.ecoroute.madrid',
  );
}
