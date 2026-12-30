// Gerado a partir de android/app/google-services.json
// ignore_for_file: type=lint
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
    apiKey: 'AIzaSyD9jhCsdGdmVC3uMgpNv91egf868dncWoM',
    appId: '1:628473939435:android:4d6241805a1a0ad64805ae',
    messagingSenderId: '628473939435',
    projectId: 'meutanquecheio-c0d02',
    storageBucket: 'meutanquecheio-c0d02.firebasestorage.app',
  );
}
