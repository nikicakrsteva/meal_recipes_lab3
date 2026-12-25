
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCzGEBughILjfyGbh_6Zw-ykH57m1EfFOk',
    appId: '1:1049331265246:android:4f0409e11488338d35dc4f',
    messagingSenderId: '1049331265246',
    projectId: 'meal-recipes-lab3',
    storageBucket: 'meal-recipes-lab3.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDVVspmzJeLX0O44e7PTsV7Cd3lgY6qZiY',
    appId: '1:1049331265246:ios:8b76f97b8106857e35dc4f',
    messagingSenderId: '1049331265246',
    projectId: 'meal-recipes-lab3',
    storageBucket: 'meal-recipes-lab3.firebasestorage.app',
    iosBundleId: 'com.example.mealRecipesStudent',
  );
}
