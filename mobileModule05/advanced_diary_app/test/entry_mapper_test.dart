// Traducción entrada <-> documento de Firestore. Detalles: docs/04-ex01.md.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/04-ex00.md).

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_diary_app/models/diary_entry.dart';
import 'package:advanced_diary_app/models/feeling.dart';
import 'package:advanced_diary_app/services/entry_mapper.dart';

void main() {
  final DateTime when = DateTime(2026, 11, 28, 9, 30);
  final EntryDraft draft = EntryDraft(
    email: 'alice@example.com',
    date: when,
    title: 'Saturday',
    feeling: Feeling.dissatisfied,
    content: 'It rained all day.',
  );

  group('draftToMap', () {
    test('exactamente cinco campos con los nombres del enunciado', () {
      final Map<String, Object?> map = draftToMap(draft);
      expect(map.keys.toSet(), {'email', 'date', 'title', 'feeling', 'content'});
    });

    test('valores: fecha Timestamp, estado de ánimo como cadena con el nombre', () {
      final Map<String, Object?> map = draftToMap(draft);
      expect(map['email'], 'alice@example.com');
      expect(map['date'], isA<Timestamp>());
      expect((map['date']! as Timestamp).toDate(), when);
      expect(map['title'], 'Saturday');
      expect(map['feeling'], 'dissatisfied');
      expect(map['content'], 'It rained all day.');
    });
  });

  group('entryFromMap', () {
    test('ida y vuelta da lo mismo', () {
      final DiaryEntry entry = entryFromMap('abc', draftToMap(draft));
      expect(entry.id, 'abc');
      expect(entry.email, draft.email);
      expect(entry.date, draft.date);
      expect(entry.title, draft.title);
      expect(entry.feeling, draft.feeling);
      expect(entry.content, draft.content);
    });

    test('un documento vacío no tumba, da valores seguros', () {
      final DiaryEntry entry = entryFromMap('x', <String, Object?>{});
      expect(entry.email, '');
      expect(entry.title, '');
      expect(entry.content, '');
      expect(entry.feeling, Feeling.neutral);
      expect(entry.date, DateTime.fromMillisecondsSinceEpoch(0));
    });

    test('los campos de tipos incorrectos tampoco tumban', () {
      final DiaryEntry entry = entryFromMap('x', <String, Object?>{
        'email': 5,
        'date': 'ayer',
        'title': null,
        'feeling': 123,
        'content': ['a'],
      });
      expect(entry.email, '');
      expect(entry.date, DateTime.fromMillisecondsSinceEpoch(0));
      expect(entry.title, '');
      expect(entry.feeling, Feeling.neutral);
      expect(entry.content, '');
    });

    test('el estado de ánimo del ejemplo del enunciado («satisfied») se lee', () {
      final DiaryEntry entry = entryFromMap('x', <String, Object?>{'feeling': 'satisfied'});
      expect(entry.feeling, Feeling.satisfied);
    });
  });
}
