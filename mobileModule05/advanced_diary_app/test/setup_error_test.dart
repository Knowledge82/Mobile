// Pantalla «Firebase no está configurado».
// (No hay test del marcador firebase_options.dart a propósito: tras el verdadero
// flutterfire configure fallaría y enseñaría a no fiarse de los tests.)
// Detalles: docs/04-ex00.md, sección sobre la configuración de Firebase.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/04-ex00.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_diary_app/ui/setup_error_page.dart';

void main() {
  testWidgets('muestra el comando flutterfire configure y el texto del error', (tester) async {
    await tester.pumpWidget(SetupErrorApp(error: StateError('boom')));

    expect(find.text('Firebase is not configured'), findsOneWidget);
    expect(find.text('flutterfire configure'), findsOneWidget);
    expect(find.textContaining('boom'), findsOneWidget);
  });
}
