import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'app_services.dart';
import 'firebase_options.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_diary_repository.dart';
import 'ui/setup_error_page.dart';

// «Sala de montaje»: aquí, y solo aquí, se levanta Firebase y se crean
// los servicios reales. Todo lo demás los recibe ya hechos.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (error) {
    // La causa más frecuente: todavía no se ejecutó `flutterfire configure`. En lugar de
    // una pantalla roja o negra mostramos unas instrucciones claras.
    runApp(SetupErrorApp(error: error));
    return;
  }

  runApp(
    DiaryApp(
      services: AppServices(
        auth: FirebaseAuthService(),
        diary: FirestoreDiaryRepository(),
      ),
    ),
  );
}
