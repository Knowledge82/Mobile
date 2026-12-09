import 'feeling.dart';

// Lo que escribe el usuario y lo que añade la app, todavía SIN número de entrada.
// El número (id) lo da la base al guardar, por eso el «borrador» no lo tiene.
class EntryDraft {
  const EntryDraft({
    required this.email,
    required this.date,
    required this.title,
    required this.feeling,
    required this.content,
  });

  final String email; // correo del autor (requisito del enunciado; en GitHub puede estar vacío)
  final DateTime date; // cuándo se escribió
  final String title;
  final Feeling feeling; // estado de ánimo del día
  final String content;
}

// Entrada que ya está en la base: el borrador más su número.
class DiaryEntry extends EntryDraft {
  const DiaryEntry({
    required this.id,
    required super.email,
    required super.date,
    required super.title,
    required super.feeling,
    required super.content,
  });

  final String id;

  // La igualdad por valor la necesitan los tests («en la lista está justo esta entrada»).
  @override
  bool operator ==(Object other) =>
      other is DiaryEntry &&
      other.id == id &&
      other.email == email &&
      other.date == date &&
      other.title == title &&
      other.feeling == feeling &&
      other.content == content;

  @override
  int get hashCode => Object.hash(id, email, date, title, feeling, content);

  @override
  String toString() => 'DiaryEntry($id, $title)';
}
