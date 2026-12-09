// MARCADOR DE POSICIÓN. Este archivo lo sustituye el comando `flutterfire configure`: crea
// el firebase_options.dart de verdad con los identificadores de TU proyecto de Firebase
// (no son secretos: la protección de los datos descansa en las reglas de la base, ver firestore.rules).
//
// Mientras no se sustituya, la app muestra una pantalla con instrucciones en vez de caerse.
// Paso a paso: docs/04-ex00.md, sección «Configuración de Firebase».

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

// El nombre de la clase y las propiedades coinciden con lo que genera flutterfire configure,
// por eso tras la sustitución no hace falta cambiar el resto del código.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase is not configured yet. Run `flutterfire configure` in the project '
      'folder (see docs/04-ex00.md).',
    );
  }
}
