// Widget del gráfico: se dibuja sin excepciones con cualquier dato y tamaño.
// (Cómo se ve exactamente la imagen no se puede comprobar con un test: eso se mira a ojo.)
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/03-ex03.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:advanced_weather_app/ui/line_chart.dart';

Widget host(Widget chart, {double width = 360, double height = 400}) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: width, height: height, child: chart)),
  ),
);

LineChart chartOf(List<ChartSeries> series, List<String> labels, {double height = 200}) =>
    LineChart(series: series, xLabels: labels, formatY: (double v) => '${v.round()}°', height: height);

const Color blue = Color(0xFF2196F3);
const Color orange = Color(0xFFFF9800);

List<String> days(int n) => [for (int i = 0; i < n; i++) 'D$i'];

void main() {
  testWidgets('una curva de 24 puntos', (tester) async {
    await tester.pumpWidget(host(chartOf(
      [ChartSeries(label: 'T', values: [for (int i = 0; i < 24; i++) 5.0 + i / 2], color: blue)],
      [for (int i = 0; i < 24; i++) '${i.toString().padLeft(2, '0')}:00'],
    )));

    expect(tester.takeException(), isNull);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('dos curvas: leyenda con etiquetas', (tester) async {
    await tester.pumpWidget(host(chartOf(
      [
        ChartSeries(label: 'Max', values: const [10, 12, 11, 9, 8, 7, 9], color: orange),
        ChartSeries(label: 'Min', values: const [2, 3, 1, 0, -1, -2, 0], color: blue),
      ],
      days(7),
    )));

    expect(tester.takeException(), isNull);
    expect(find.text('Max'), findsOneWidget);
    expect(find.text('Min'), findsOneWidget);
  });

  testWidgets('una curva: sin leyenda', (tester) async {
    await tester.pumpWidget(host(chartOf(
      [ChartSeries(label: 'Temperature', values: const [1, 2, 3], color: blue)],
      days(3),
    )));

    expect(find.text('Temperature'), findsNothing);
  });

  testWidgets('los datos vacíos no la tumban', (tester) async {
    await tester.pumpWidget(host(chartOf(
      [ChartSeries(label: 'T', values: const [], color: blue)],
      const [],
    )));
    await tester.pumpWidget(host(chartOf(const [], const [])));

    expect(tester.takeException(), isNull);
  });

  testWidgets('un punto y valores iguales no la tumban (división entre cero)', (tester) async {
    await tester.pumpWidget(host(chartOf(
      [ChartSeries(label: 'T', values: const [5], color: blue)],
      days(1),
    )));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(host(chartOf(
      [ChartSeries(label: 'T', values: const [5, 5, 5, 5], color: blue)],
      days(4),
    )));
    expect(tester.takeException(), isNull);
  });

  testWidgets('área diminuta: el gráfico simplemente no dibuja nada', (tester) async {
    await tester.pumpWidget(host(
      chartOf([ChartSeries(label: 'T', values: const [1, 2, 3], color: blue)], days(3), height: 20),
      width: 30,
    ));

    expect(tester.takeException(), isNull);
  });

  testWidgets('valores negativos y grandes', (tester) async {
    await tester.pumpWidget(host(chartOf(
      [ChartSeries(label: 'T', values: const [-40.5, -12, 0, 33.3, 48], color: blue)],
      days(5),
    )));

    expect(tester.takeException(), isNull);
  });

  testWidgets('etiqueta con sentido para el lector de pantalla', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(host(LineChart(
      series: [ChartSeries(label: 'T', values: const [1, 2], color: blue)],
      xLabels: const ['a', 'b'],
      formatY: (double v) => '$v',
      semanticsLabel: 'Temperature chart',
    )));

    expect(find.bySemanticsLabel('Temperature chart'), findsOneWidget);
    handle.dispose();
  });
}
