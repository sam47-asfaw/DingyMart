import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart';

/// Which Firebase app each platform talks to. Only Android is registered so
/// far; `flutterfire configure` rewrites this file with the others.
FirebaseOptions get firebaseOptions {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return _android;
  }
  throw UnsupportedError(
    'DingyMart has no Firebase app for this platform yet. '
    'Run "flutterfire configure" to add one.',
  );
}

/// The same values as `android/app/google-services.json`.
const _android = FirebaseOptions(
  apiKey: 'AIzaSyDCj3vqYQrz_09jizC9bwOFlb2A01XrrOo',
  appId: '1:698045517166:android:f72e17bb641f7dc891457f',
  messagingSenderId: '698045517166',
  projectId: 'dingymart',
  storageBucket: 'dingymart.appspot.com',
);
