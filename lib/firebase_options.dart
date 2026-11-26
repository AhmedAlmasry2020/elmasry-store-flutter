// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/firebase_options.dart - Firebase project configuration.
//
// The values below come from the Firebase console:
// Project settings > General > Your apps > web app (elmasry-store-web).
// They are client identifiers, not secrets - they ship inside every app.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCzCfvr1Gq4sP26bp2ZtIX2wlcyJRqXvE8',
    authDomain: 'elmasry-store-fbd07.firebaseapp.com',
    projectId: 'elmasry-store-fbd07',
    storageBucket: 'elmasry-store-fbd07.firebasestorage.app',
    messagingSenderId: '537574723673',
    appId: '1:537574723673:web:ccbfdc54200f8b3232e148',
  );

  // Android uses the same project; paste the android app config here when
  // adding an Android build (or drop in google-services.json).
  static const FirebaseOptions android = web;
}
