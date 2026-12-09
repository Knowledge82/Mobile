import 'services/auth_service.dart';
import 'services/diary_repository.dart';

// Todo lo que las pantallas necesitan del mundo exterior, en un solo paquete. Los servicios reales
// se crean en main.dart, y en los tests se ponen dobles (inyección de
// dependencias por constructores, sin paquetes adicionales).
class AppServices {
  const AppServices({
    required this.auth,
    required this.diary,
    this.now = DateTime.now,
  });

  final AuthService auth;
  final DiaryRepository diary;

  // «Qué hora es» lo pone el test, para que las fechas de las entradas se conozcan de antemano.
  final DateTime Function() now;
}
