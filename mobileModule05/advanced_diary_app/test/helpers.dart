// Ayudantes comunes de los tests de widgets: arrancar la app con dobles.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:advanced_diary_app/app.dart';
import 'package:advanced_diary_app/app_services.dart';

import 'fakes.dart';

// «Ahora» en los tests: sábado, 28 de noviembre de 2026, 09:30.
final DateTime fixedNow = DateTime(2026, 11, 28, 9, 30);

class Harness {
  Harness({FakeAuthService? auth, FakeDiaryRepository? diary})
    : auth = auth ?? FakeAuthService(),
      diary = diary ?? FakeDiaryRepository();

  final FakeAuthService auth;
  final FakeDiaryRepository diary;

  AppServices get services => AppServices(auth: auth, diary: diary, now: () => fixedNow);
}

// Arranca la app y espera a que todo se asiente (incluida la transición automática
// al perfil, si el inicio de sesión ya se hizo).
Future<Harness> pumpApp(WidgetTester tester, {Harness? harness}) async {
  final Harness h = harness ?? Harness();
  addTearDown(h.auth.dispose);
  addTearDown(h.diary.dispose);
  await tester.pumpWidget(DiaryApp(services: h.services));
  await tester.pumpAndSettle();
  return h;
}

// Pulsar un botón/icono y esperar a que acaben las animaciones.
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// Esperar a que un cambio «de fuera» (h.diary.add sin pulsar nada) llegue hasta la pantalla.
// El camino es largo: StreamController -> Stream.multi del doble -> StreamBuilder -> setState -> fotograma.
// Cada salto cuesta un microtask, y un solo pump() puede dibujar el fotograma ANTES de que
// llegue el último. Por eso: varias vueltas cortas y, al final, asentar las animaciones.
Future<void> pumpStream(WidgetTester tester) async {
  for (int i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  await tester.pumpAndSettle();
}

Finder get welcomeText => find.text('Diary');
Finder get loginButton => find.widgetWithText(FilledButton, 'Login');
Finder get googleButton => find.text('Continue with Google');
Finder get githubButton => find.text('Continue with GitHub');
Finder get newEntryButton => find.text('New diary entry');

// Pantalla «como un teléfono»: 360 x 800 píxeles lógicos (1080 x 2400 con densidad 3).
// La pantalla de test por defecto es de 800 x 600: un calendario con seis semanas y dos pestañas
// van justos en ella, y parte de las filas quedaría fuera del borde.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

// Pantalla baja y ancha (teléfono en horizontal): comprobación de que «nada se desborda».
void useLandscapeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1600, 720);
  tester.view.devicePixelRatio = 2.0; // 800 x 360 lógicos
  addTearDown(tester.view.reset);
}

Finder get profileTab => find.widgetWithText(NavigationDestination, 'Profile');
Finder get agendaTab => find.widgetWithText(NavigationDestination, 'Agenda');
