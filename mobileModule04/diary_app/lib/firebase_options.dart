// Identificadores del proyecto de Firebase «diary-app-7334f» para Android.
//
// Es el mismo contenido que generaría `flutterfire configure`; aquí está escrito a mano a partir del
// google-services.json de la consola (no hace falta Firebase CLI, que en el campus pide permisos).
// El nombre de la clase y de las propiedades coincide con el del comando, así que si algún día se
// ejecuta `flutterfire configure`, simplemente sobrescribe este archivo.
//
// NO son secretos: son identificadores públicos que cada app cliente lleva dentro. Los datos están
// protegidos por las reglas de Firestore (firestore.rules) y por el inicio de sesión, no por ocultar
// estas claves. Los secretos de verdad (el «client secret» de GitHub) viven solo en la consola de Firebase.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    // Solo se ha registrado la app de Android (el enunciado se prueba en el teléfono).
    throw UnsupportedError(
      'Firebase is configured only for Android. Run `flutterfire configure` to add other platforms.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCuvLplYmhBLxBlSHn21vX1N3tO8IWCz6Q',
    appId: '1:393877927811:android:d391191e01c4fcac2fa8b6',
    messagingSenderId: '393877927811',
    projectId: 'diary-app-7334f',
    storageBucket: 'diary-app-7334f.firebasestorage.app',
  );
}
