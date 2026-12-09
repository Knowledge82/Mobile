// Ayudantes comunes de los tests de widgets: buscar texto en la página de la pestaña, arrancar
// la app con dobles, «escribir y pulsar buscar».

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:advanced_weather_app/main.dart';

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
