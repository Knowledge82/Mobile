// Pruebas de weather_app (módulo 01, ex00 + ex01).
//
// Ejecución: `flutter test`. Si alguna prueba falla, primero hay que decidir
// quién se equivoca: la prueba o el código. Ver docs/01-ex01.md.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:weather_app/main.dart';
import 'package:weather_app/search_request.dart';
import 'package:weather_app/weather_tab.dart';

// El texto justo en la página de la pestaña (y no en la barra inferior,
// donde están las mismas palabras).
Finder pageText(String text) =>
    find.descendant(of: find.byType(TabBarView), matching: find.text(text));

// Botón de la pestaña en la barra inferior.
Finder barTab(String title) =>
    find.descendant(of: find.byType(TabBar), matching: find.text(title));

// Índice de la pestaña seleccionada en el TabController.
int selectedIndex(WidgetTester tester) =>
    DefaultTabController.of(tester.element(find.byType(TabBarView))).index;

void main() {
  group('modelo', () {
    test('label de SearchRequest', () {
      expect(const TextSearch('Paris').label, 'Paris');
      expect(const GeolocationSearch().label, 'Geolocation');
    });

    test('pestañas: son tres, en el orden correcto y con los nombres correctos', () {
      expect(WeatherTab.values.map((WeatherTab t) => t.title), [
        'Currently',
        'Today',
        'Weekly',
      ]);
    });
  });

  group('ex00: barra inferior', () {
    testWidgets('al empezar está seleccionada la primera pestaña, Currently', (tester) async {
      await tester.pumpWidget(const WeatherApp());

      expect(selectedIndex(tester), 0);
      expect(pageText('Currently'), findsOneWidget);
    });

    testWidgets('en la barra hay tres pestañas con nombres e iconos', (tester) async {
      await tester.pumpWidget(const WeatherApp());

      expect(find.byType(Tab), findsNWidgets(3));
      for (final WeatherTab tab in WeatherTab.values) {
        expect(barTab(tab.title), findsOneWidget);
        expect(find.byIcon(tab.icon), findsOneWidget);
      }
    });

    testWidgets('pulsar una pestaña cambia la página', (tester) async {
      await tester.pumpWidget(const WeatherApp());

      await tester.tap(barTab('Today'));
      await tester.pumpAndSettle();
      expect(selectedIndex(tester), 1);
      expect(pageText('Today'), findsOneWidget);

      await tester.tap(barTab('Weekly'));
      await tester.pumpAndSettle();
      expect(selectedIndex(tester), 2);
      expect(pageText('Weekly'), findsOneWidget);
    });

    testWidgets('deslizar a izquierda y derecha también cambia la página', (tester) async {
      await tester.pumpWidget(const WeatherApp());

      await tester.fling(find.byType(TabBarView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(selectedIndex(tester), 1);
      expect(pageText('Today'), findsOneWidget);

      await tester.fling(find.byType(TabBarView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();
      expect(selectedIndex(tester), 0);
      expect(pageText('Currently'), findsOneWidget);
    });
  });

  group('ex01: barra superior', () {
    testWidgets('el texto introducido se ve en todas las pestañas', (tester) async {
      await tester.pumpWidget(const WeatherApp());

      await tester.enterText(find.byType(TextField), 'Paris');
      await tester.pump();
      expect(pageText('Currently'), findsOneWidget);
      expect(pageText('Paris'), findsOneWidget);

      await tester.tap(barTab('Today'));
      await tester.pumpAndSettle();
      expect(pageText('Today'), findsOneWidget);
      expect(pageText('Paris'), findsOneWidget);

      await tester.tap(barTab('Weekly'));
      await tester.pumpAndSettle();
      expect(pageText('Weekly'), findsOneWidget);
      expect(pageText('Paris'), findsOneWidget);
    });

    testWidgets('el botón de geolocalización muestra Geolocation', (tester) async {
      await tester.pumpWidget(const WeatherApp());

      await tester.tap(find.byIcon(Icons.my_location));
      await tester.pump();
      expect(pageText('Currently'), findsOneWidget);
      expect(pageText('Geolocation'), findsOneWidget);

      await tester.tap(barTab('Weekly'));
      await tester.pumpAndSettle();
      expect(pageText('Weekly'), findsOneWidget);
      expect(pageText('Geolocation'), findsOneWidget);
    });

    testWidgets('la geolocalización vacía el campo, un texto nuevo la sustituye', (
      tester,
    ) async {
      await tester.pumpWidget(const WeatherApp());

      await tester.enterText(find.byType(TextField), 'Paris');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.my_location));
      await tester.pump();

      final TextField field = tester.widget(find.byType(TextField));
      expect(field.controller!.text, isEmpty);
      expect(pageText('Paris'), findsNothing);
      expect(pageText('Geolocation'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Rome');
      await tester.pump();
      expect(pageText('Rome'), findsOneWidget);
      expect(pageText('Geolocation'), findsNothing);
    });

    testWidgets('un campo vacío o con solo espacios = no se buscó nada', (tester) async {
      await tester.pumpWidget(const WeatherApp());

      await tester.enterText(find.byType(TextField), 'Paris');
      await tester.pump();
      expect(pageText('Paris'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      expect(pageText('Paris'), findsNothing);
      expect(pageText('Currently'), findsOneWidget);
    });

    testWidgets('el texto se recorta por los bordes', (tester) async {
      await tester.pumpWidget(const WeatherApp());

      await tester.enterText(find.byType(TextField), '  Paris  ');
      await tester.pump();
      expect(pageText('Paris'), findsOneWidget);
    });
  });

  group('adaptabilidad: ni un solo overflow', () {
    const Map<String, Size> sizes = {
      'teléfono estrecho': Size(320, 480),
      'teléfono': Size(390, 844),
      'teléfono en horizontal': Size(844, 390),
      'horizontal bajo': Size(640, 280),
      'tableta': Size(1024, 768),
      'web ancha': Size(1600, 900),
    };

    sizes.forEach((String name, Size size) {
      testWidgets(name, (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const WeatherApp());
        await tester.enterText(find.byType(TextField), 'Saint-Petersburg');
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(pageText('Saint-Petersburg'), findsOneWidget);
      });
    });

    testWidgets('fuente grande y un texto larguísimo', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(const WeatherApp());
      await tester.enterText(find.byType(TextField), 'Very long name ' * 20);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
