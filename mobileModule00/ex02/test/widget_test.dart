import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ex02/main.dart';

const List<String> _labels = [
  '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
  '.', 'AC', 'C', '=', '+', '-', '*', '/',
];

void _setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('shows AppBar, two fields with 0 and all buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.widgetWithText(AppBar, 'Calculator'), findsOneWidget);

    final List<TextField> fields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields.length, 2);
    expect(fields.map((TextField f) => f.controller!.text), ['0', '0']);

    expect(find.byType(FilledButton), findsNWidgets(_labels.length));
    for (final String label in _labels) {
      expect(find.widgetWithText(FilledButton, label), findsOneWidget);
    }
  });

  // ВКЛЮЧИТЬ после слоя 4 (когда у кнопок появится обработчик с debugPrint):
  // удалить строку `skip: true,` ниже. (У testWidgets skip это bool, а не строка.)
  testWidgets('every button prints its text to the debug console',
      skip: true, // layer 4: button handler is not implemented yet
      (WidgetTester tester) async {
    final List<String?> printed = <String?>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => printed.add(message);
    addTearDown(() => debugPrint = original);

    await tester.pumpWidget(const MyApp());
    for (final String label in _labels) {
      await tester.tap(find.widgetWithText(FilledButton, label));
    }

    expect(
      printed,
      _labels.map((String l) => 'button pressed :$l').toList(),
    );
  });

  for (final Size size in const <Size>[
    Size(320, 480), // маленький телефон, портрет
    Size(400, 800), // обычный телефон, портрет
    Size(800, 360), // телефон, ландшафт
    Size(1280, 800), // планшет или окно браузера
  ]) {
    testWidgets('no layout errors at ${size.width}x${size.height}',
        (WidgetTester tester) async {
      _setScreen(tester, size);
      await tester.pumpWidget(const MyApp());

      expect(tester.takeException(), isNull);
      expect(find.byType(FilledButton), findsNWidgets(_labels.length));
    });
  }
}
