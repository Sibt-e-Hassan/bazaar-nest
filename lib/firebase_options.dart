// File generated from google-services.json — project: bazar-nest
// ignore_for_file: type=lint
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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ── Android ─────────────────────────────────────────────────────────────────
  // Source: android/app/google-services.json › client[0]
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDZ--_sYsiasiwt4Ro8Qi3cAeEMBK7HPAU',
    appId: '1:166729683708:android:7a7c60b86ca9fe8f66bd79',
    messagingSenderId: '166729683708',
    projectId: 'bazar-nest',
    storageBucket: 'bazar-nest.firebasestorage.app',
  );

  // ── iOS ──────────────────────────────────────────────────────────────────────
  // NOTE: download GoogleService-Info.plist from Firebase Console (bazar-nest)
  // and place it at ios/Runner/GoogleService-Info.plist, then update these values.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDZ--_sYsiasiwt4Ro8Qi3cAeEMBK7HPAU',
    appId: '1:166729683708:ios:placeholder',
    messagingSenderId: '166729683708',
    projectId: 'bazar-nest',
    storageBucket: 'bazar-nest.firebasestorage.app',
    iosBundleId: 'com.bznest.bazaarnest',
  );

  // ── Web ──────────────────────────────────────────────────────────────────────
  // NOTE: register a web app in Firebase Console (bazar-nest) and update these.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDZ--_sYsiasiwt4Ro8Qi3cAeEMBK7HPAU',
    appId: '1:166729683708:web:placeholder',
    messagingSenderId: '166729683708',
    projectId: 'bazar-nest',
    authDomain: 'bazar-nest.firebaseapp.com',
    storageBucket: 'bazar-nest.firebasestorage.app',
  );
}