import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

import '../models/diary_entry.dart';
import '../models/feeling.dart';

// Traducción «entrada <-> lo que hay en Firestore». Aparte del repositorio, para
// comprobarla con tests normales (sin base y sin internet).
//
// Campos del documento (nombres como en el enunciado: email, date, title, feeling, content):
//   email    string      correo del autor
//   date     timestamp   cuándo se escribió
//   title    string      título
//   feeling  string      nombre del valor de Feeling ('satisfied', ...)
//   content  string      texto de la entrada

const String fieldEmail = 'email';
const String fieldDate = 'date';
const String fieldTitle = 'title';
const String fieldFeeling = 'feeling';
const String fieldContent = 'content';

Map<String, Object?> draftToMap(EntryDraft draft) => {
  fieldEmail: draft.email,
  // Timestamp: tipo de fecha nativo de Firestore (en la consola se ve como fecha y hora).
  fieldDate: Timestamp.fromDate(draft.date),
  fieldTitle: draft.title,
  fieldFeeling: draft.feeling.name,
  fieldContent: draft.content,
};

// Leemos CON TOLERANCIA: un campo que falta o está mal da un valor seguro, y no
// una excepción. Si no, una sola entrada estropeada (digamos, añadida a mano en la
// consola) tumbaría toda la lista.
DiaryEntry entryFromMap(String id, Map<String, Object?> data) => DiaryEntry(
  id: id,
  email: _string(data[fieldEmail]),
  date: _date(data[fieldDate]),
  title: _string(data[fieldTitle]),
  feeling: Feeling.fromName(data[fieldFeeling]),
  content: _string(data[fieldContent]),
);

String _string(Object? value) => value is String ? value : '';

DateTime _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.fromMillisecondsSinceEpoch(0); // la fecha no se lee: «1970»
}
