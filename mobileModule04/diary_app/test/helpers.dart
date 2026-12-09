// Ayudantes comunes de los tests de widgets: arrancar la app con dobles.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:diary_app/app.dart';
import 'package:diary_app/app_services.dart';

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

Finder get welcomeText => find.text('Welcome to your Diary');
Finder get loginButton => find.widgetWithText(FilledButton, 'Login');
Finder get googleButton => find.text('Continue with Google');
Finder get githubButton => find.text('Continue with GitHub');
Finder get newEntryButton => find.text('New diary entry');
