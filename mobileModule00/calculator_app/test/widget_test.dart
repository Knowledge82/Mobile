import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:calculator_app/main.dart';

const List<String> _labels = [
  '0',
  '1',
  '2',
  '3',
  '4',
  '5',
  '6',
  '7',
  '8',
  '9',
  '.',
  'AC',
  'C',
  '=',
  '+',
  '-',
  '*',
  '/',
];

void _setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

// Pulsa los botones uno a uno. La clave 'AC' es un solo botón, las demás van por carácter.
Future<void> _tapKeys(WidgetTester tester, String keys) async {
  for (final Match m in RegExp('AC|.').allMatches(keys)) {
    await tester.tap(find.widgetWithText(FilledButton, m.group(0)!));
    await tester.pump();
  }
}

// Texto del campo: 0 es la expresión (la de arriba), 1 es el resultado (el de abajo).
String _text(WidgetTester tester, int index) {
  final List<TextField> fields = tester
      .widgetList<TextField>(find.byType(TextField))
      .toList();
  return fields[index].controller!.text;
}

void main() {
  testWidgets('shows AppBar, two fields with 0 and all buttons', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.widgetWithText(AppBar, 'Calculator'), findsOneWidget);

    final List<TextField> fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields.length, 2);
    expect(fields.map((TextField f) => f.controller!.text), ['0', '0']);

    expect(find.byType(FilledButton), findsNWidgets(_labels.length));
    for (final String label in _labels) {
      expect(find.widgetWithText(FilledButton, label), findsOneWidget);
    }
  });

  testWidgets('every button prints its text to the debug console', (
    WidgetTester tester,
  ) async {
    final List<String?> printed = <String?>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => printed.add(message);
    addTearDown(() => debugPrint = original);

    await tester.pumpWidget(const MyApp());
    for (final String label in _labels) {
      await tester.tap(find.widgetWithText(FilledButton, label));
    }

    expect(printed, _labels.map((String l) => 'button pressed :$l').toList());
  });

  group('calculator flows', () {
    testWidgets('example from the subject: 59-89+-20/6', (
      WidgetTester tester,
    ) async {
      _setScreen(tester, const Size(400, 800));
      await tester.pumpWidget(const MyApp());

      await _tapKeys(tester, '59-89+-20/6');
      expect(_text(tester, 0), '59-89+-20/6');
      expect(_text(tester, 1), '0'); // el resultado se calcula solo con "="

      await _tapKeys(tester, '=');
      expect(_text(tester, 1), '-33.333333333333336');
    });

    testWidgets('priority of operations: 1+2*3-5/2 = 4.5', (
      WidgetTester tester,
    ) async {
      _setScreen(tester, const Size(400, 800));
      await tester.pumpWidget(const MyApp());

      await _tapKeys(tester, '1+2*3-5/2=');
      expect(_text(tester, 0), '1+2*3-5/2');
      expect(_text(tester, 1), '4.5');
    });

    testWidgets('C deletes the last char, AC clears everything', (
      WidgetTester tester,
    ) async {
      _setScreen(tester, const Size(400, 800));
      await tester.pumpWidget(const MyApp());

      await _tapKeys(tester, '12*3=');
      expect(_text(tester, 1), '36');

      await _tapKeys(tester, 'C');
      expect(_text(tester, 0), '12*');
      expect(_text(tester, 1), '36'); // C no toca el resultado

      await _tapKeys(tester, 'AC');
      expect(_text(tester, 0), '0');
      expect(_text(tester, 1), '0');
    });

    testWidgets('division by zero shows Error and the app keeps working', (
      WidgetTester tester,
    ) async {
      _setScreen(tester, const Size(400, 800));
      await tester.pumpWidget(const MyApp());

      await _tapKeys(tester, '1/0=');
      expect(_text(tester, 1), 'Error');
      expect(tester.takeException(), isNull);

      await _tapKeys(tester, 'AC2+2=');
      expect(_text(tester, 1), '4');
    });

    testWidgets('mashing every key never throws', (WidgetTester tester) async {
      _setScreen(tester, const Size(400, 800));
      await tester.pumpWidget(const MyApp());

      await _tapKeys(tester, '..--**//++==CC.=/0=-=*=AC=C.-.-.');
      await _tapKeys(tester, '9' * 60);
      await _tapKeys(tester, '*=');
      expect(tester.takeException(), isNull);
      expect(_text(tester, 0).length, lessThanOrEqualTo(50));
    });

    testWidgets('rotation in the middle of an expression keeps the text', (
      WidgetTester tester,
    ) async {
      _setScreen(tester, const Size(400, 800));
      await tester.pumpWidget(const MyApp());
      await _tapKeys(tester, '12+34=');

      _setScreen(tester, const Size(800, 360));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(_text(tester, 0), '12+34');
      expect(_text(tester, 1), '46');
    });
  });

  for (final Size size in const <Size>[
    Size(320, 480), // teléfono pequeño, vertical
    Size(400, 800), // teléfono normal, vertical
    Size(800, 360), // teléfono, horizontal
    Size(1280, 800), // tableta o ventana del navegador
  ]) {
    testWidgets('no layout errors at ${size.width}x${size.height}', (
      WidgetTester tester,
    ) async {
      _setScreen(tester, size);
      await tester.pumpWidget(const MyApp());
      await _tapKeys(tester, '59-89+-20/6=');

      expect(tester.takeException(), isNull);
      expect(find.byType(FilledButton), findsNWidgets(_labels.length));
    });
  }
}
