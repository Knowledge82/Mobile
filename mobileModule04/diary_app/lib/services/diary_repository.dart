import '../models/diary_entry.dart';

// Qué puede salir mal al trabajar con la base.
sealed class DiaryFailure implements Exception {
  const DiaryFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

// Las reglas de la base no lo permitieron (usuario equivocado, no pasó la validación de datos).
class DiaryPermissionDenied extends DiaryFailure {
  const DiaryPermissionDenied()
    : super('The database refused this action. Try signing out and in again.');
}

// Sin conexión con el servidor.
class DiaryUnavailable extends DiaryFailure {
  const DiaryUnavailable()
    : super('Cannot reach the database. Check your internet connection.');
}

class DiaryUnknownFailure extends DiaryFailure {
  const DiaryUnknownFailure([String details = ''])
    : super(details == '' ? 'Something went wrong with the diary.' : 'Something went wrong: $details');
}

// Almacén de entradas. Las pantallas solo conocen esta interfaz; el trabajo real con
// Firestore está oculto en FirestoreDiaryRepository, y en los tests hay un doble.
abstract interface class DiaryRepository {
  // Lista viva de entradas del usuario, las nuevas arriba. Envía una lista nueva en
  // cada cambio (se añadió, se borró, llegó desde otro dispositivo), por eso
  // la pantalla no tiene que «actualizarla» a mano. Los errores llegan como error en el flujo.
  Stream<List<DiaryEntry>> watchEntries(String userId);

  // Crear una entrada. El Future termina cuando el SERVIDOR confirma: sin red
  // puede tardar mucho (y la entrada ya se ve en watchEntries).
  Future<void> add(String userId, EntryDraft draft);

  // Borrar una entrada (la misma observación sobre la espera del servidor).
  Future<void> delete(String userId, String entryId);
}
