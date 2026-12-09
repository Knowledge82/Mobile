// Tests de widget de toda la pantalla con dobles de los servicios: lo que ve el usuario.
// El tiempo en los tests es simulado: tester.pump(Duration) «adelanta» los temporizadores.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/02-ex0*.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medium_weather_app/failures.dart';
import 'package:medium_weather_app/main.dart';
import 'package:medium_weather_app/ui/suggestions_list.dart';
import 'package:medium_weather_app/ui/today_view.dart';

import 'fakes.dart';

// Texto justo en la página de la pestaña (y no en la barra inferior, que tiene las mismas palabras).
Finder pageText(String text) => find.descendant(
  of: find.byType(TabBarView),
  matching: find.text(text),
);

Finder pageTextContaining(String text) => find.descendant(
  of: find.byType(TabBarView),
  matching: find.textContaining(text),
);

Finder barTab(String title) => find.descendant(
  of: find.byType(TabBar),
  matching: find.text(title),
);

int selectedIndex(WidgetTester tester) =>
    DefaultTabController.of(tester.element(find.byType(TabBarView))).index;

// Dejar que la cadena de llamadas async llegue al final y se redibuje.
Future<void> settle(WidgetTester tester, [Duration time = Duration.zero]) async {
  await tester.pump(time);
  await tester.pump();
}

Future<Rig> pumpApp(WidgetTester tester, {Rig? rig}) async {
  final Rig r = rig ?? Rig();
  addTearDown(r.controller.dispose);
  await tester.pumpWidget(WeatherApp(controller: r.controller));
  await settle(tester);
  return r;
}

Future<void> typeAndSubmit(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await settle(tester);
}

void main() {
  group('ex00: geolocalización al arrancar', () {
    testWidgets('GPS permitido: en Currently se ven el lugar y el tiempo', (tester) async {
      await pumpApp(tester);

      expect(selectedIndex(tester), 0);
      expect(pageText('Barcelona'), findsOneWidget);
      expect(pageText('Catalonia, Spain'), findsOneWidget);
      expect(pageText('12.3°C'), findsOneWidget);
      expect(pageText('Partly cloudy'), findsOneWidget);
      expect(pageText('Wind: 10.5 km/h'), findsOneWidget);
    });

    testWidgets('GPS denegado: la app sigue viva y lo avisa', (tester) async {
      final Rig rig = Rig();
      rig.location.result = const LocationDeniedFailure();
      await pumpApp(tester, rig: rig);

      expect(pageTextContaining('No access to your location'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget); // la búsqueda está disponible
    });

    testWidgets('tras la denegación se puede buscar una ciudad', (tester) async {
      final Rig rig = Rig();
      rig.location.result = const LocationDeniedFailure();
      await pumpApp(tester, rig: rig);

      await typeAndSubmit(tester, 'Paris');

      expect(pageText('Paris'), findsOneWidget);
      expect(pageTextContaining('No access to your location'), findsNothing);
    });

    testWidgets('el botón de geolocalización vacía el campo y vuelve a pedir el GPS', (tester) async {
      final Rig rig = await pumpApp(tester);
      await typeAndSubmit(tester, 'Paris');
      expect(pageText('Paris'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.my_location));
      await settle(tester);

      final TextField field = tester.widget(find.byType(TextField));
      expect(field.controller!.text, isEmpty);
      expect(rig.location.calls, 2);
      expect(pageText('Barcelona'), findsOneWidget);
    });
  });

  group('ex01: búsqueda y sugerencias', () {
    testWidgets('escribimos Par: aparecen sugerencias con región y país', (tester) async {
      await pumpApp(tester);

      await tester.enterText(find.byType(TextField), 'Par');
      await settle(tester, const Duration(milliseconds: 400));

      expect(find.byType(SuggestionsList), findsOneWidget);
      expect(find.text('Paris'), findsOneWidget);
      expect(find.text('Île-de-France, France'), findsOneWidget);
      expect(find.text('Parma'), findsOneWidget);
      expect(find.text('Emilia-Romagna, Italy'), findsOneWidget);
    });

    testWidgets('elegir una sugerencia: tiempo de esa ciudad, campo rellenado, lista cerrada', (tester) async {
      final Rig rig = await pumpApp(tester);
      await tester.enterText(find.byType(TextField), 'Par');
      await settle(tester, const Duration(milliseconds: 400));

      await tester.tap(find.text('Emilia-Romagna, Italy'));
      await settle(tester);

      expect(find.byType(SuggestionsList), findsNothing);
      expect(pageText('Parma'), findsOneWidget);
      final TextField field = tester.widget(find.byType(TextField));
      expect(field.controller!.text, 'Parma');
      expect(rig.weather.requested.last, parma);
    });

    testWidgets('la búsqueda sin elegir de la lista (Enter) funciona', (tester) async {
      await pumpApp(tester);

      await typeAndSubmit(tester, 'Paris');

      expect(pageText('Paris'), findsOneWidget);
      expect(find.byType(SuggestionsList), findsNothing);
    });
  });

  group('ex02: pestañas', () {
    testWidgets('Today: lista por horas con temperatura, descripción y viento', (tester) async {
      await pumpApp(tester);

      await tester.tap(barTab('Today'));
      await tester.pumpAndSettle();

      expect(pageText('Barcelona'), findsOneWidget);
      expect(pageText('00:00  Overcast'), findsOneWidget);
      expect(pageText('5.0°C'), findsOneWidget);
      expect(pageText('Wind: 4.0 km/h'), findsOneWidget);

      // más abajo en la lista (se desplaza)
      await tester.scrollUntilVisible(
        find.text('23:00  Slight rain'),
        300,
        scrollable: find.descendant(
          of: find.byType(TodayView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('23:00  Slight rain'), findsOneWidget);
    });

    testWidgets('Weekly: fechas, mín. y máx., descripción', (tester) async {
      await pumpApp(tester);

      await tester.tap(barTab('Weekly'));
      await tester.pumpAndSettle();

      expect(pageText('2026-11-28'), findsOneWidget);
      expect(pageText('Clear sky'), findsWidgets); // días pares: 0, 2, 4, 6
      expect(pageText('min 3.0°C\nmax 11.0°C'), findsOneWidget);
    });

    testWidgets('tras buscar seguimos en la misma pestaña, con datos nuevos', (tester) async {
      await pumpApp(tester);
      await tester.tap(barTab('Today'));
      await tester.pumpAndSettle();

      await typeAndSubmit(tester, 'Paris');

      expect(selectedIndex(tester), 1);
      expect(pageText('Paris'), findsOneWidget);
    });

    testWidgets('al cambiar de pestaña, en todas están los datos de la última búsqueda', (tester) async {
      await pumpApp(tester);
      await typeAndSubmit(tester, 'Paris');

      for (final String title in ['Today', 'Weekly', 'Currently']) {
        await tester.tap(barTab(title));
        await tester.pumpAndSettle();
        expect(pageText('Paris'), findsOneWidget);
      }
    });
  });

  group('ex03: errores', () {
    testWidgets('la ciudad no existe: el mensaje se queda hasta que se escribe una ciudad válida', (tester) async {
      await pumpApp(tester);

      await typeAndSubmit(tester, 'Atlantis');
      expect(pageTextContaining('"Atlantis" was not found'), findsOneWidget);

      await settle(tester, const Duration(seconds: 60)); // pasa el tiempo, el mensaje sigue en su sitio
      expect(pageTextContaining('"Atlantis" was not found'), findsOneWidget);

      // el mensaje se ve también en las demás pestañas
      await tester.tap(barTab('Weekly'));
      await tester.pumpAndSettle();
      expect(pageTextContaining('"Atlantis" was not found'), findsOneWidget);

      await typeAndSubmit(tester, 'Paris');
      expect(pageTextContaining('was not found'), findsNothing);
      expect(pageText('Paris'), findsOneWidget);
    });

    testWidgets('sin conexión: el mensaje se queda y desaparece solo al recuperarla', (tester) async {
      final Rig rig = Rig();
      rig.weather.failure = const ConnectionFailure();
      await pumpApp(tester, rig: rig);

      expect(pageTextContaining('Connection problem'), findsOneWidget);
      await settle(tester, const Duration(seconds: 5)); // aún sin conexión
      expect(pageTextContaining('Connection problem'), findsOneWidget);

      rig.weather.failure = null; // volvió internet
      await settle(tester, const Duration(seconds: 11)); // más que el intervalo de reintento

      expect(pageTextContaining('Connection problem'), findsNothing);
      expect(pageText('Barcelona'), findsOneWidget);
    });

    testWidgets('búsqueda con la conexión cortada: mensaje de conexión, no de ciudad', (tester) async {
      final Rig rig = await pumpApp(tester);
      rig.geocoding.failure = const ConnectionFailure();

      await typeAndSubmit(tester, 'Paris');
      expect(pageTextContaining('Connection problem'), findsOneWidget);

      // para que al final del test no quede un temporizador de reintento
      rig.geocoding.failure = null;
      await settle(tester, const Duration(seconds: 11));
      expect(pageText('Paris'), findsOneWidget);
    });
  });

  group('adaptabilidad: ningún overflow', () {
    const Map<String, Size> sizes = {
      'teléfono estrecho': Size(320, 480),
      'teléfono': Size(390, 844),
      'teléfono en horizontal': Size(844, 390),
      'horizontal bajo': Size(640, 280),
      'tableta': Size(1024, 768),
      'pantalla ancha': Size(1600, 900),
    };

    sizes.forEach((String name, Size size) {
      testWidgets('$name: todas las pestañas, sugerencias, error', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await pumpApp(tester);
        for (final String title in ['Today', 'Weekly', 'Currently']) {
          await tester.tap(barTab(title));
          await tester.pumpAndSettle();
        }

        await tester.enterText(find.byType(TextField), 'Par');
        await settle(tester, const Duration(milliseconds: 400));
        expect(find.byType(SuggestionsList), findsOneWidget);

        await typeAndSubmit(tester, 'Atlantis'); // mensaje de error

        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('fuente grande en todas las pestañas', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpApp(tester);
      for (final String title in ['Today', 'Weekly', 'Currently']) {
        await tester.tap(barTab(title));
        await tester.pumpAndSettle();
      }

      expect(tester.takeException(), isNull);
    });
  });
}
