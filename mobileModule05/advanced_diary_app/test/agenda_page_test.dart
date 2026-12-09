// ex01 (agenda): la página con el calendario dentro de la aplicación completa.
// Detalles: docs/05-ex01.md.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/05-ex00.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:advanced_diary_app/models/diary_entry.dart';
import 'package:advanced_diary_app/models/feeling.dart';
import 'package:advanced_diary_app/ui/month_calendar.dart';

import 'fakes.dart';
import 'helpers.dart';

// «Hoy» en los tests: 28 de noviembre de 2026 (sábado), ver helpers.dart.
List<DiaryEntry> sampleDiary() => [
  sampleEntry(1, title: 'Morning', date: DateTime(2026, 11, 28, 8, 5)),
  sampleEntry(2, title: 'Evening', date: DateTime(2026, 11, 28, 21, 15), feeling: Feeling.dissatisfied),
  sampleEntry(3, title: 'Yesterday', date: DateTime(2026, 11, 27, 12, 0)),
  sampleEntry(4, title: 'Next month', date: DateTime(2026, 12, 2, 10, 30)),
];

Future<Harness> openAgenda(WidgetTester tester, {List<DiaryEntry>? entries}) async {
  usePhoneScreen(tester);
  final Harness h = Harness(
    auth: FakeAuthService(signedIn: alice),
    diary: FakeDiaryRepository(entries: entries ?? sampleDiary()),
  );
  await pumpApp(tester, harness: h);
  await tapAndSettle(tester, agendaTab);
  return h;
}

Finder day(int y, int m, int d) => find.byKey(dayCellKey(DateTime(y, m, d)));

void main() {
  group('apertura de la página', () {
    testWidgets('muestra la fecha actual: mes, día de hoy elegido y sus entradas', (tester) async {
      await openAgenda(tester);

      expect(find.text('Diary agenda'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('28 November 2026'), findsOneWidget); // cabecera de la lista
      expect(find.text('Morning'), findsOneWidget);
      expect(find.text('Evening'), findsOneWidget);
      expect(find.text('Yesterday'), findsNothing); // eso es de ayer
    });

    testWidgets('las entradas del día van de las tardías a las tempranas, bajo el título la hora', (tester) async {
      await openAgenda(tester);

      expect(find.text('21:15'), findsOneWidget);
      expect(find.text('08:05'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Evening')).dy,
        lessThan(tester.getTopLeft(find.text('Morning')).dy),
      );
    });

    testWidgets('en la pestaña «Agenda» no hay botón de nueva entrada (solo está en el perfil)', (tester) async {
      await openAgenda(tester);

      expect(newEntryButton, findsNothing);
    });

    testWidgets('diario vacío: hay calendario, y en la lista una pista', (tester) async {
      await openAgenda(tester, entries: []);

      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('No entries on this day.'), findsOneWidget);
    });
  });

  group('elegir una fecha', () {
    testWidgets('elegimos ayer: cambian la cabecera y la lista', (tester) async {
      await openAgenda(tester);

      await tapAndSettle(tester, day(2026, 11, 27));

      expect(find.text('27 November 2026'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Morning'), findsNothing);
    });

    testWidgets('día sin entradas: «No entries on this day.»', (tester) async {
      await openAgenda(tester);

      await tapAndSettle(tester, day(2026, 11, 20));

      expect(find.text('20 November 2026'), findsOneWidget);
      expect(find.text('No entries on this day.'), findsOneWidget);
    });

    testWidgets('pulsamos un día gris del mes siguiente: el calendario pasa de página', (tester) async {
      await openAgenda(tester);

      await tapAndSettle(tester, day(2026, 12, 2)); // se ve como «cola» en la cuadrícula de noviembre

      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('Next month'), findsOneWidget);
    });

    testWidgets('las flechas pasan los meses; el día elegido no cambia', (tester) async {
      await openAgenda(tester);

      await tapAndSettle(tester, find.byTooltip('Next month'));

      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('28 November 2026'), findsOneWidget); // la selección se mantuvo
      expect(find.text('Morning'), findsOneWidget);
    });

    testWidgets('Today vuelve a hoy desde otro mes', (tester) async {
      await openAgenda(tester);
      await tapAndSettle(tester, find.byTooltip('Previous month'));
      await tapAndSettle(tester, day(2026, 10, 10));
      expect(find.text('10 October 2026'), findsOneWidget);

      await tapAndSettle(tester, find.text('Today'));

      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('28 November 2026'), findsOneWidget);
      expect(find.text('Evening'), findsOneWidget);
    });

    testWidgets('cambiar al perfil y volver no restablece el día elegido', (tester) async {
      await openAgenda(tester);
      await tapAndSettle(tester, day(2026, 11, 27));

      await tapAndSettle(tester, profileTab);
      expect(find.text('My diary'), findsOneWidget);
      await tapAndSettle(tester, agendaTab);

      expect(find.text('27 November 2026'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
    });
  });

  group('lectura y borrado', () {
    testWidgets('pulsar una entrada la abre', (tester) async {
      await openAgenda(tester);

      await tapAndSettle(tester, find.text('Evening'));

      expect(find.text('Text of day 2.'), findsOneWidget);
      expect(find.text('Sad'), findsOneWidget);
      expect(find.text('2026-11-28 21:15'), findsOneWidget);
    });

    testWidgets('papelera: pregunta, confirmación, la entrada desaparece de la lista del día', (tester) async {
      final Harness h = await openAgenda(tester);

      final Finder row = find.widgetWithText(ListTile, 'Morning');
      await tapAndSettle(tester, find.descendant(of: row, matching: find.byTooltip('Delete entry')));
      expect(find.text('Delete this entry?'), findsOneWidget);
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Delete'));

      expect(h.diary.deleted, ['seed1']);
      expect(find.text('Morning'), findsNothing);
      expect(find.text('Evening'), findsOneWidget); // la segunda entrada del día sigue en su sitio
    });

    testWidgets('se borró la última entrada del día: aparece «No entries on this day.»', (tester) async {
      final Harness h = await openAgenda(tester);
      await tapAndSettle(tester, day(2026, 11, 27));

      await tapAndSettle(tester, find.byTooltip('Delete entry'));
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Delete'));

      expect(h.diary.deleted, ['seed3']);
      expect(find.text('No entries on this day.'), findsOneWidget);
    });

    testWidgets('Cancel en la pregunta: la entrada sigue en su sitio', (tester) async {
      final Harness h = await openAgenda(tester);
      await tapAndSettle(tester, find.byTooltip('Delete entry').first);

      await tapAndSettle(tester, find.text('Cancel'));

      expect(h.diary.deleted, isEmpty);
      expect(find.text('Morning'), findsOneWidget);
    });

    testWidgets('borrado desde la ventana de lectura', (tester) async {
      final Harness h = await openAgenda(tester);
      await tapAndSettle(tester, find.text('Morning'));

      await tapAndSettle(tester, find.widgetWithText(TextButton, 'Delete'));
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Delete'));

      expect(h.diary.deleted, ['seed1']);
      expect(find.text('Morning'), findsNothing);
    });
  });

  group('en tiempo real', () {
    testWidgets('una entrada llegada desde otro dispositivo aparece sola en la lista del día', (tester) async {
      final Harness h = await openAgenda(tester);
      expect(find.text('Surprise'), findsNothing);

      await h.diary.add(
        'u-alice',
        EntryDraft(
          email: 'alice@example.com',
          date: DateTime(2026, 11, 28, 22, 0),
          title: 'Surprise',
          feeling: Feeling.verySatisfied,
          content: 'From another phone.',
        ),
      );
      await tester.pump();

      expect(find.text('Surprise'), findsOneWidget);
    });

    testWidgets('bajo los días con entradas se ven marcas (para el lector de pantalla: «N entries»)', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      addTearDown(handle.dispose);
      await openAgenda(tester);

      String label(int d) => tester.getSemantics(day(2026, 11, d)).label;

      expect(label(28), '28 November 2026, today, 2 entries');
      expect(label(27), '27 November 2026, 1 entry');
      expect(label(26), '26 November 2026');
    });
  });

  group('pantalla', () {
    testWidgets('teléfono en horizontal: nada se desborda, la lista se alcanza desplazando', (tester) async {
      useLandscapeScreen(tester);
      final Harness h = Harness(
        auth: FakeAuthService(signedIn: alice),
        diary: FakeDiaryRepository(entries: sampleDiary()),
      );
      await pumpApp(tester, harness: h);
      await tapAndSettle(tester, agendaTab);

      await tester.scrollUntilVisible(find.text('Evening'), 200, scrollable: find.byType(Scrollable).first);

      expect(tester.takeException(), isNull);
      expect(find.text('Evening'), findsOneWidget);
    });
  });
}
