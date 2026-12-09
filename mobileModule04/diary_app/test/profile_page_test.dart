// ex01: perfil: lista, creación, lectura, borrado, funcionamiento sin red.
// Detalles: docs/04-ex01.md.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/04-ex00.md).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:diary_app/app.dart';
import 'package:diary_app/config.dart';
import 'package:diary_app/models/app_user.dart';
import 'package:diary_app/models/feeling.dart';
import 'package:diary_app/services/diary_repository.dart';

import 'fakes.dart';
import 'helpers.dart';

// Perfil de un usuario que ya ha entrado; las entradas están en el doble de la base.
Future<Harness> openProfile(
  WidgetTester tester, {
  FakeDiaryRepository? diary,
  AppUser? user,
}) async {
  final Harness h = Harness(
    auth: FakeAuthService(signedIn: user ?? alice),
    diary: diary ?? FakeDiaryRepository(),
  );
  return pumpApp(tester, harness: h);
}

Finder get titleField => find.widgetWithText(TextFormField, 'Title');
Finder get contentField => find.widgetWithText(TextFormField, 'Dear diary...');

void main() {
  group('lista de entradas', () {
    testWidgets('diario vacío: pista de cómo empezar', (tester) async {
      await openProfile(tester);

      expect(find.textContaining('No entries yet'), findsOneWidget);
      expect(newEntryButton, findsOneWidget);
    });

    testWidgets('entradas en la lista: título, fecha, icono de estado de ánimo; las nuevas arriba', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(
        entries: [
          sampleEntry(3, title: 'Third'),
          sampleEntry(5, title: 'Fifth', feeling: Feeling.veryDissatisfied),
          sampleEntry(4, title: 'Fourth'),
        ],
      );
      await openProfile(tester, diary: diary);

      expect(find.text('Fifth'), findsOneWidget);
      expect(find.text('2026-11-05'), findsOneWidget);
      expect(find.byIcon(Icons.sentiment_very_dissatisfied), findsOneWidget);
      final double yFifth = tester.getTopLeft(find.text('Fifth')).dy;
      final double yFourth = tester.getTopLeft(find.text('Fourth')).dy;
      final double yThird = tester.getTopLeft(find.text('Third')).dy;
      expect(yFifth, lessThan(yFourth));
      expect(yFourth, lessThan(yThird));
    });

    testWidgets('nos suscribimos a las entradas de ESTE usuario, una sola vez', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository();
      await openProfile(tester, diary: diary);

      expect(diary.watchCalls, ['u-alice']);
      await tester.pump(const Duration(seconds: 1));
      expect(diary.watchCalls, hasLength(1)); // los redibujados no recrean la suscripción
    });

    testWidgets('mientras no llega la lista: indicador de carga', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository()..silent = true;
      final Harness h = Harness(auth: FakeAuthService(signedIn: alice), diary: diary);
      addTearDown(h.auth.dispose);
      addTearDown(h.diary.dispose);
      await tester.pumpWidget(DiaryApp(services: h.services));
      await tester.pump(); // transición inicial
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('error de la base: mensaje y «Try again» se suscribe de nuevo', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository()..watchFailure = const DiaryUnavailable();
      await openProfile(tester, diary: diary);

      expect(find.textContaining('Cannot reach the database'), findsOneWidget);

      diary.watchFailure = null; // volvió la conexión
      await tapAndSettle(tester, find.text('Try again'));

      expect(diary.watchCalls, hasLength(2));
      expect(find.textContaining('No entries yet'), findsOneWidget);
    });

    testWidgets('las entradas ajenas no se muestran', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(
        entries: [sampleEntry(1, title: 'Mine')],
        owner: 'someone-else',
      );
      await openProfile(tester, diary: diary);

      expect(find.text('Mine'), findsNothing);
    });
  });

  group('creación de entradas', () {
    testWidgets('el formulario vacío no se guarda: pistas «Required»', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository();
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, newEntryButton);

      await tapAndSettle(tester, find.text('Save'));

      expect(find.text('Required'), findsNWidgets(2)); // título y texto
      expect(diary.added, isEmpty);
    });

    testWidgets('los espacios en lugar de texto también cuentan como vacío', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository();
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, newEntryButton);

      await tester.enterText(titleField, '   ');
      await tester.enterText(contentField, '  ');
      await tapAndSettle(tester, find.text('Save'));

      expect(diary.added, isEmpty);
    });

    testWidgets('rellenado y guardado: la entrada fue a la base con correo y fecha, la lista se actualizó', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository();
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, newEntryButton);

      await tester.enterText(titleField, '  A good day  ');
      await tester.tap(find.text('Very happy'));
      await tester.enterText(contentField, 'We walked by the sea.');
      await tapAndSettle(tester, find.text('Save'));

      expect(diary.added, hasLength(1));
      expect(diary.added.single.email, 'alice@example.com');
      expect(diary.added.single.date, fixedNow);
      expect(diary.added.single.title, 'A good day'); // los bordes recortados
      expect(diary.added.single.feeling, Feeling.verySatisfied);
      expect(diary.added.single.content, 'We walked by the sea.');

      // la ventana se cerró, en la lista está la entrada nueva
      expect(find.text('Dear diary...'), findsNothing);
      expect(find.text('A good day'), findsOneWidget);
      expect(find.text('2026-11-28'), findsOneWidget);
      expect(find.textContaining('No entries yet'), findsNothing);
    });

    testWidgets('el estado de ánimo por defecto es neutral', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository();
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, newEntryButton);
      await tester.enterText(titleField, 'T');
      await tester.enterText(contentField, 'C');
      await tapAndSettle(tester, find.text('Save'));

      expect(diary.added.single.feeling, Feeling.neutral);
    });

    testWidgets('Cancel: no se guarda nada', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository();
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, newEntryButton);
      await tester.enterText(titleField, 'draft');

      await tapAndSettle(tester, find.text('Cancel'));

      expect(diary.added, isEmpty);
      expect(find.text('Dear diary...'), findsNothing);
    });

    testWidgets('con una cuenta de GitHub sin correo la entrada se guarda con el correo vacío', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(owner: 'u-gh');
      await openProfile(tester, diary: diary, user: noMail);
      await tapAndSettle(tester, newEntryButton);
      await tester.enterText(titleField, 'T');
      await tester.enterText(contentField, 'C');
      await tapAndSettle(tester, find.text('Save'));

      expect(diary.added.single.email, '');
      expect(find.text('T'), findsOneWidget);
    });

    testWidgets('la base lo rechazó (reglas): mensaje, ventana cerrada, sin entrada', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository()..writeFailure = const DiaryPermissionDenied();
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, newEntryButton);
      await tester.enterText(titleField, 'T');
      await tester.enterText(contentField, 'C');
      await tapAndSettle(tester, find.text('Save'));

      expect(find.textContaining('refused this action'), findsOneWidget);
      expect(find.text('T'), findsNothing);
    });

    testWidgets('sin red el servidor no responde: la entrada ya está en la lista, a los 8 segundos un mensaje sincero', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository()..writeGate = Completer<void>();
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, newEntryButton);
      await tester.enterText(titleField, 'Offline note');
      await tester.enterText(contentField, 'No signal here.');
      await tester.tap(find.text('Save'));
      await tester.pump(); // la ventana se cierra, la entrada sale
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Offline note'), findsOneWidget); // se ve al instante, sin esperar al servidor
      expect(find.textContaining('Saved on this device'), findsNothing);

      await tester.pump(writeConfirmationTimeout + const Duration(seconds: 1));
      await tester.pump();

      expect(find.textContaining('Saved on this device'), findsOneWidget);
      expect(find.text('Offline note'), findsOneWidget);
    });
  });

  group('lectura de una entrada', () {
    testWidgets('pulsar una entrada la abre completa', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(
        entries: [
          sampleEntry(
            7,
            title: 'Long day',
            content: 'First line.\nSecond line.',
            feeling: Feeling.dissatisfied,
            date: DateTime(2026, 11, 7, 18, 45),
          ),
        ],
      );
      await openProfile(tester, diary: diary);

      await tapAndSettle(tester, find.text('Long day'));

      expect(find.text('First line.\nSecond line.'), findsOneWidget);
      expect(find.text('2026-11-07 18:45'), findsOneWidget);
      expect(find.text('Sad'), findsOneWidget); // etiqueta del estado de ánimo
      expect(find.text('Close'), findsOneWidget);
    });

    testWidgets('Close cierra la ventana, la entrada se queda', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(entries: [sampleEntry(7, title: 'Keep me')]);
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, find.text('Keep me'));

      await tapAndSettle(tester, find.text('Close'));

      expect(find.text('Text of day 7.'), findsNothing);
      expect(find.text('Keep me'), findsOneWidget);
      expect(diary.deleted, isEmpty);
    });
  });

  group('borrado de una entrada', () {
    testWidgets('botón de borrar en la fila: pregunta, confirmación, la lista se actualizó', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(
        entries: [sampleEntry(1, title: 'Keep'), sampleEntry(2, title: 'Remove me')],
      );
      await openProfile(tester, diary: diary);

      final Finder row = find.widgetWithText(ListTile, 'Remove me');
      await tapAndSettle(tester, find.descendant(of: row, matching: find.byTooltip('Delete entry')));
      expect(find.text('Delete this entry?'), findsOneWidget);
      expect(diary.deleted, isEmpty); // mientras no se confirme, no se ha borrado nada

      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Delete'));

      expect(diary.deleted, ['seed2']);
      expect(find.text('Remove me'), findsNothing);
      expect(find.text('Keep'), findsOneWidget);
    });

    testWidgets('Cancel en la pregunta: la entrada sigue en su sitio', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(entries: [sampleEntry(1, title: 'Stay')]);
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, find.byTooltip('Delete entry'));

      await tapAndSettle(tester, find.text('Cancel'));

      expect(diary.deleted, isEmpty);
      expect(find.text('Stay'), findsOneWidget);
    });

    testWidgets('borrado desde la ventana de lectura: una pregunta, la entrada desaparece', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(entries: [sampleEntry(1, title: 'Gone soon')]);
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, find.text('Gone soon'));

      await tapAndSettle(tester, find.widgetWithText(TextButton, 'Delete'));
      expect(find.text('Delete this entry?'), findsOneWidget);
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Delete'));

      expect(diary.deleted, ['seed1']);
      expect(find.text('Gone soon'), findsNothing);
      expect(find.textContaining('No entries yet'), findsOneWidget);
    });

    testWidgets('la base lo rechazó: mensaje, la entrada se queda en la lista', (tester) async {
      final FakeDiaryRepository diary = FakeDiaryRepository(entries: [sampleEntry(1, title: 'Protected')])
        ..writeFailure = const DiaryPermissionDenied();
      await openProfile(tester, diary: diary);
      await tapAndSettle(tester, find.byTooltip('Delete entry'));
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Delete'));

      expect(find.textContaining('refused this action'), findsOneWidget);
      expect(find.text('Protected'), findsOneWidget);
    });
  });
}
