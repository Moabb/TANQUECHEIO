import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions não foi configurado para Web ainda.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions para iOS será adicionado quando ativarmos o alvo iOS.',
        );
      default:
        throw UnsupportedError(
          'Plataforma não suportada em DefaultFirebaseOptions.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDtasSpyDU4pCmtApLgWSivSyY2VBZvzvo',
    appId: '1:299878672786:android:42f0baa4ff99280c57b94b',
    messagingSenderId: '299878672786',
    projectId: 'tanque-cheio-308b3',
    storageBucket: 'tanque-cheio-308b3.firebasestorage.app',
  );
}