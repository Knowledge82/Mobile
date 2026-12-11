// Tests del diseño del módulo 03 por ejercicios: qué exige exactamente el enunciado y cómo
// se puede comprobar sin mirar (presencia, cantidad, posición, desplazamiento).
// La belleza no se puede comprobar con un test: ver la «comprobación manual» en docs/03-ex0*.md.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/03-ex00.md ... docs/03-ex04.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:advanced_weather_app/config.dart';
import 'package:advanced_weather_app/models/coordinates.dart';
import 'package:advanced_weather_app/models/place.dart';
import 'package:advanced_weather_app/models/weather_report.dart';
import 'package:advanced_weather_app/ui/app_background.dart';
import 'package:advanced_weather_app/ui/line_chart.dart';
import 'package:advanced_weather_app/ui/suggestions_list.dart';
import 'package:advanced_weather_app/ui/today_view.dart';
import 'package:advanced_weather_app/ui/weekly_view.dart';

import 'fakes.dart';
import 'helpers.dart';

// Tamaño de ventana en píxeles lógicos (devicePixelRatio = 1).
void setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Finder onPage(Finder finder) => find.descendant(of: find.byType(TabBarView), matching: finder);

Future<void> openTab(WidgetTester tester, String title) async {
  await tester.tap(barTab(title));
  await tester.pumpAndSettle();
}

void main() {
  group('ex00: barra de búsqueda', () {
    testWidgets('se entiende qué se busca aquí: pista en el campo e icono de lupa', (tester) async {
      await pumpApp(tester);

      expect(find.text('Search for a city...'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('el campo destaca: blanco y casi totalmente opaco', (tester) async {
      await pumpApp(tester);

      final TextField field = tester.widget(find.byType(TextField));
      final Color? fill = field.decoration?.fillColor;
      expect(field.decoration?.filled, isTrue);
      expect(fill, isNotNull);
      expect(fill!.a, greaterThan(0.9)); // casi sin transparencia: contraste sobre cualquier fondo
    });

    testWidgets('el botón de geolocalización se ve, tiene descripción y es suficientemente grande', (tester) async {
      await pumpApp(tester);

      final Finder button = find.byTooltip('Use my location');
      expect(button, findsOneWidget);
      final Size size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(40)); // para pulsar con el dedo
      expect(size.height, greaterThanOrEqualTo(40));
    });

    testWidgets('el icono del botón de geolocalización contrasta con el botón (WCAG: mínimo 4,5:1)', (tester) async {
      await pumpApp(tester);

      final Finder button = find.byTooltip('Use my location');
      final Icon icon = tester.widget<Icon>(
        find.descendant(of: button, matching: find.byIcon(Icons.my_location)),
      );
      // El botón relleno usa el color primario del tema como fondo.
      final Color background = Theme.of(tester.element(button)).colorScheme.primary;

      final double a = icon.color!.computeLuminance();
      final double b = background.computeLuminance();
      final double ratio = (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
      expect(ratio, greaterThanOrEqualTo(4.5));
    });

    testWidgets('la cruz solo aparece cuando hay texto y lo borra junto con las sugerencias', (tester) async {
      await pumpApp(tester);
      expect(find.byIcon(Icons.close), findsNothing);

      await tester.enterText(find.byType(TextField), 'Par');
      await settle(tester, const Duration(milliseconds: 400));
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byType(SuggestionsList), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await settle(tester);

      final TextField field = tester.widget(find.byType(TextField));
      expect(field.controller!.text, isEmpty);
      expect(find.byType(SuggestionsList), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('no más de cinco sugerencias, aunque haya muchas más ciudades', (tester) async {
      final Rig rig = Rig(cities: springfields); // 8 ciudades «Springfield N»
      await pumpApp(tester, rig: rig);

      await tester.enterText(find.byType(TextField), 'Spring');
      await settle(tester, const Duration(milliseconds: 400));

      final Finder rows = find.descendant(
        of: find.byType(SuggestionsList),
        matching: find.byType(ListTile),
      );
      expect(rows, findsNWidgets(maxSuggestions));
    });

    testWidgets('el nombre de la ciudad en la sugerencia va en negrita, más que región y país', (tester) async {
      await pumpApp(tester);
      await tester.enterText(find.byType(TextField), 'Par');
      await settle(tester, const Duration(milliseconds: 400));

      final Text name = tester.widget(find.text('Paris'));
      final Text subtitle = tester.widget(find.text('Île-de-France, France'));
      expect(name.style?.fontWeight, FontWeight.w700);
      expect(subtitle.style?.fontWeight, isNot(FontWeight.w700));
      expect(name.style!.fontSize!, greaterThan(subtitle.style?.fontSize ?? 14));
    });
  });

  group('ex01: fondo', () {
    testWidgets('un solo fondo para toda la app y es una imagen de assets', (tester) async {
      await pumpApp(tester);

      expect(find.byType(AppBackground), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      final Image image = tester.widget(find.byType(Image));
      expect((image.image as AssetImage).assetName, backgroundAsset);
    });

    testWidgets('el fondo cubre toda la pantalla', (tester) async {
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester);

      expect(tester.getSize(find.byType(AppBackground)), const Size(390, 844));
      expect(tester.getSize(find.byType(Image)), const Size(390, 844));
      final Image image = tester.widget(find.byType(Image));
      expect(image.fit, BoxFit.cover);
    });

    testWidgets('la interfaz va ENCIMA del fondo, y el propio Scaffold es transparente', (tester) async {
      await pumpApp(tester);

      expect(
        find.descendant(of: find.byType(AppBackground), matching: find.byType(Scaffold)),
        findsOneWidget,
      );
      final Scaffold scaffold = tester.widget(find.byType(Scaffold));
      expect(scaffold.backgroundColor, Colors.transparent);
    });

    testWidgets('al cambiar de pestaña el fondo es el mismo (no se recrea)', (tester) async {
      await pumpApp(tester);
      final Element before = tester.element(find.byType(AppBackground));
      final Element imageBefore = tester.element(find.byType(Image));

      for (final String title in ['Today', 'Weekly', 'Currently']) {
        await openTab(tester, title);
        expect(find.byType(AppBackground), findsOneWidget);
        expect(find.byType(Image), findsOneWidget); // no se duplica
        expect(identical(tester.element(find.byType(AppBackground)), before), isTrue);
        expect(identical(tester.element(find.byType(Image)), imageBefore), isTrue);
      }
    });

    testWidgets('el fondo sobrevive tanto a la búsqueda como al error', (tester) async {
      await pumpApp(tester);
      final Element before = tester.element(find.byType(AppBackground));

      await typeAndSubmit(tester, 'Paris');
      await typeAndSubmit(tester, 'Atlantis'); // no existe esa ciudad: mensaje de error

      expect(find.byType(Image), findsOneWidget);
      expect(identical(tester.element(find.byType(AppBackground)), before), isTrue);
    });
  });

  group('ex02: Currently', () {
    testWidgets('toda la información está en pantalla sin desplazar', (tester) async {
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester);

      final Rect screen = const Offset(0, 0) & const Size(390, 844);
      for (final Finder finder in [
        onPage(find.text('Barcelona')), // ciudad
        onPage(find.text('Catalonia, Spain')), // región y país
        onPage(find.byIcon(Icons.wb_cloudy)), // icono del tiempo (código 2)
        onPage(find.text('12.3°C')), // temperatura
        onPage(find.text('Partly cloudy')), // descripción
        onPage(find.text('Wind: 10.5 km/h')), // viento
      ]) {
        expect(finder, findsOneWidget);
        expect(screen.contains(tester.getCenter(finder)), isTrue);
      }
    });

    testWidgets('teléfono en horizontal: todo cabe sin desplazar (dos columnas)', (tester) async {
      setScreen(tester, const Size(844, 390));
      await pumpApp(tester);

      // Hasta dónde llega la zona útil: la barra de pestañas de abajo.
      final double limit = tester.getTopLeft(barTab('Today')).dy;
      for (final Finder finder in [
        onPage(find.text('Barcelona')),
        onPage(find.text('Catalonia, Spain')),
        onPage(find.byIcon(Icons.wb_cloudy)),
        onPage(find.text('12.3°C')),
        onPage(find.text('Partly cloudy')),
        onPage(find.text('Wind: 10.5 km/h')),
      ]) {
        expect(finder, findsOneWidget);
        expect(tester.getCenter(finder).dy, lessThan(limit));
      }
    });

    testWidgets('jerarquía: la temperatura es mayor que la descripción, y la descripción mayor que el viento', (tester) async {
      await pumpApp(tester);

      double size(String text) =>
          tester.widget<Text>(onPage(find.text(text))).style!.fontSize!;
      expect(size('12.3°C'), greaterThan(size('Partly cloudy')));
      expect(size('Partly cloudy'), greaterThan(size('Wind: 10.5 km/h')));
    });

    testWidgets('de noche, luna en vez de sol', (tester) async {
      final Rig rig = Rig();
      rig.weather.reportBuilder = (place) => WeatherReport(
        place: place,
        current: const CurrentWeather(temperature: -3, weatherCode: 0, windSpeed: 5, isDay: false),
        hourly: const [],
        daily: const [],
      );
      await pumpApp(tester, rig: rig);

      expect(onPage(find.byIcon(Icons.nights_stay)), findsOneWidget);
      expect(onPage(find.byIcon(Icons.wb_sunny)), findsNothing);
      expect(onPage(find.text('-3.0°C')), findsOneWidget);
    });

    testWidgets('el lugar no tiene región ni país: mostramos solo el nombre', (tester) async {
      final Rig rig = Rig();
      rig.reverse.result = const Place(name: 'Nowhere', coordinates: Coordinates(0, 0));
      await pumpApp(tester, rig: rig);

      expect(onPage(find.text('Nowhere')), findsOneWidget);
    });
  });

  group('ex03: Today', () {
    testWidgets('gráfico de temperatura del día: una curva, 24 horas, etiquetas de horas', (tester) async {
      await pumpApp(tester);
      await openTab(tester, 'Today');

      final LineChart chart = tester.widget(onPage(find.byType(LineChart)));
      expect(chart.series, hasLength(1));
      expect(chart.series.single.values, hasLength(24));
      expect(chart.series.single.values.first, 5.0);
      expect(chart.xLabels.first, '00:00');
      expect(chart.xLabels.last, '23:00');
      expect(chart.formatY(12.4), '12°');
    });

    testWidgets('en cada fila: hora, temperatura, tiempo (icono y texto), viento', (tester) async {
      await pumpApp(tester);
      await openTab(tester, 'Today');

      expect(onPage(find.text('00:00  Overcast')), findsOneWidget); // hora y descripción
      expect(onPage(find.text('5.0°C')), findsOneWidget); // temperatura
      expect(onPage(find.text('Wind: 4.0 km/h')), findsOneWidget); // viento
      expect(onPage(find.byIcon(Icons.cloud)), findsWidgets); // icono de nublado
    });

    testWidgets('pantalla alta: el gráfico se queda en su sitio, solo se desplaza la lista', (tester) async {
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester);
      await openTab(tester, 'Today');

      final Offset chartBefore = tester.getTopLeft(onPage(find.byType(LineChart)));
      final Finder list = find.descendant(of: find.byType(TodayView), matching: find.byType(ListView));
      await tester.drag(list, const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(onPage(find.byType(LineChart))), chartBefore); // el gráfico no se movió
      expect(onPage(find.text('00:00  Overcast')), findsNothing); // las primeras filas se desplazaron
    });

    testWidgets('todo el día accesible desplazando: de 00:00 a 23:00', (tester) async {
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester);
      await openTab(tester, 'Today');

      await tester.scrollUntilVisible(
        find.text('23:00  Slight rain'),
        300,
        scrollable: find.descendant(of: find.byType(TodayView), matching: find.byType(Scrollable)),
      );

      expect(find.text('23:00  Slight rain'), findsOneWidget);
    });

    testWidgets('ventana justa (horizontal): se desplaza todo, el gráfico también', (tester) async {
      setScreen(tester, const Size(640, 300));
      await pumpApp(tester);
      await openTab(tester, 'Today');

      final Offset chartBefore = tester.getTopLeft(onPage(find.byType(LineChart)));
      await tester.drag(
        find.descendant(of: find.byType(TodayView), matching: find.byType(ListView)),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(onPage(find.byType(LineChart))).dy, lessThan(chartBefore.dy));
      expect(tester.takeException(), isNull);
    });

    testWidgets('sin datos por horas: la pantalla funciona y sin errores', (tester) async {
      final Rig rig = Rig();
      rig.weather.reportBuilder = (place) => WeatherReport(
        place: place,
        current: const CurrentWeather(temperature: 1, weatherCode: 3, windSpeed: 1),
        hourly: const [],
        daily: const [],
      );
      await pumpApp(tester, rig: rig);
      await openTab(tester, 'Today');

      expect(tester.takeException(), isNull);
      expect(onPage(find.text('Barcelona')), findsOneWidget);
    });
  });

  group('ex04: Weekly', () {
    testWidgets('gráfico con dos curvas: máximo y mínimo a 7 días, etiquetas de días de la semana', (tester) async {
      await pumpApp(tester);
      await openTab(tester, 'Weekly');

      final LineChart chart = tester.widget(onPage(find.byType(LineChart)));
      expect(chart.series, hasLength(2));
      expect(chart.series.map((ChartSeries s) => s.label), ['Max', 'Min']);
      expect(chart.series[0].values, [11, 12, 13, 14, 15, 16, 17]); // sampleReport: 11 + d
      expect(chart.series[1].values, [3, 4, 5, 6, 7, 8, 9]); // 3 + d
      expect(chart.xLabels, ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri']);
      expect(chart.series[0].color, isNot(chart.series[1].color)); // las curvas se distinguen
    });

    testWidgets('la leyenda etiqueta las curvas', (tester) async {
      await pumpApp(tester);
      await openTab(tester, 'Weekly');

      expect(onPage(find.text('Max')), findsOneWidget);
      expect(onPage(find.text('Min')), findsOneWidget);
    });

    testWidgets('la lista tiene los 7 días de la semana en orden, con mín., máx. y tiempo', (tester) async {
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester);
      await openTab(tester, 'Weekly');

      final Finder scrollable = find.descendant(
        of: find.byType(WeeklyView),
        matching: find.byType(Scrollable),
      );
      for (final String day in [
        'Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday',
      ]) {
        await tester.scrollUntilVisible(find.text(day), 200, scrollable: scrollable);
        expect(find.text(day), findsOneWidget);
      }
      // última fila (viernes, d = 6): mín. 9, máx. 17, día par: cielo despejado
      expect(find.text('min 9.0°C\nmax 17.0°C'), findsOneWidget);
      expect(find.text('Clear sky'), findsWidgets);
      expect(find.byIcon(Icons.wb_sunny), findsWidgets);
    });

    testWidgets('pantalla alta: el gráfico en su sitio, la lista se desplaza', (tester) async {
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester);
      await openTab(tester, 'Weekly');

      final Offset chartBefore = tester.getTopLeft(onPage(find.byType(LineChart)));
      await tester.drag(
        find.descendant(of: find.byType(WeeklyView), matching: find.byType(ListView)),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(onPage(find.byType(LineChart))), chartBefore);
    });

    testWidgets('tras una búsqueda nueva seguimos en Weekly, con gráfico y lista nuevos', (tester) async {
      await pumpApp(tester);
      await openTab(tester, 'Weekly');

      await typeAndSubmit(tester, 'Paris');

      expect(selectedIndex(tester), 2);
      expect(onPage(find.text('Paris')), findsOneWidget);
      expect(onPage(find.byType(LineChart)), findsOneWidget);
    });
  });

  group('todas las pestañas con distintos tamaños y fuente grande', () {
    const Map<String, Size> sizes = {
      'teléfono estrecho': Size(320, 480),
      'teléfono': Size(390, 844),
      'horizontal': Size(844, 390),
      'horizontal bajo': Size(640, 280),
      'tableta': Size(1024, 768),
      'pantalla ancha': Size(1600, 900),
    };

    sizes.forEach((String name, Size size) {
      testWidgets('$name: sin overflow', (tester) async {
        setScreen(tester, size);
        await pumpApp(tester);

        for (final String title in ['Today', 'Weekly', 'Currently']) {
          await openTab(tester, title);
          expect(tester.takeException(), isNull, reason: '$name / $title');
        }
      });
    });

    testWidgets('fuente grande ×2 en el teléfono', (tester) async {
      setScreen(tester, const Size(360, 640));
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpApp(tester);

      for (final String title in ['Today', 'Weekly', 'Currently']) {
        await openTab(tester, title);
        expect(tester.takeException(), isNull, reason: title);
      }
    });
  });
}
