import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/diary_entry.dart';
import 'diary_repository.dart';
import 'entry_mapper.dart';

// Almacén real sobre Cloud Firestore.
//
// Dónde están las entradas:  users/{uid}/entries/{id}
//   users            colección de usuarios (documentos-«carpeta», sin datos propios)
//   {uid}            identificador del usuario de Firebase Auth
//   entries          sus entradas; cada una con id automático
//
// Así las entradas «ajenas» son inaccesibles por la propia RUTA (las reglas de firestore.rules
// comparan el uid de la ruta con el uid del usuario que ha entrado), y no hace falta un índice compuesto.
class FirestoreDiaryRepository implements DiaryRepository {
  FirestoreDiaryRepository([FirebaseFirestore? firestore])
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _entries(String userId) =>
      _db.collection('users').doc(userId).collection('entries');

  @override
  Stream<List<DiaryEntry>> watchEntries(String userId) {
    return _entries(userId)
        .orderBy(fieldDate, descending: true) // las nuevas arriba
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => [
            for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs)
              entryFromMap(doc.id, doc.data()),
          ],
        )
        .transform(
          StreamTransformer<List<DiaryEntry>, List<DiaryEntry>>.fromHandlers(
            handleError: (Object error, StackTrace stack, EventSink<List<DiaryEntry>> sink) {
              sink.addError(_translate(error), stack);
            },
          ),
        );
  }

  @override
  Future<void> add(String userId, EntryDraft draft) async {
    try {
      await _entries(userId).add(draftToMap(draft));
    } catch (e) {
      throw _translate(e);
    }
  }

  @override
  Future<void> delete(String userId, String entryId) async {
    try {
      await _entries(userId).doc(entryId).delete();
    } catch (e) {
      throw _translate(e);
    }
  }

  // Error de Firestore -> nuestro error. Códigos: permission-denied (las reglas no lo permitieron),
  // unavailable (sin conexión).
  static DiaryFailure _translate(Object error) {
    if (error is DiaryFailure) return error;
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return const DiaryPermissionDenied();
        case 'unavailable':
          return const DiaryUnavailable();
      }
      return DiaryUnknownFailure(error.code);
    }
    return DiaryUnknownFailure('$error');
  }
}
