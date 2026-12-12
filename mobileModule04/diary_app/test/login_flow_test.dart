// ex00: página de inicio de sesión y camino hasta el perfil. Detalles: docs/04-ex00.md.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:diary_app/services/auth_service.dart';

import 'fakes.dart';
import 'helpers.dart';

void main() {
  group('página de inicio de sesión', () {
    testWidgets('saludo y botón Login', (tester) async {
      await pumpApp(tester);

      expect(welcomeText, findsOneWidget);
      expect(loginButton, findsOneWidget);
    });

    testWidgets('sin sesión: Login abre la página de inicio con Google y GitHub', (tester) async {
      await pumpApp(tester);

      await tapAndSettle(tester, loginButton);

      expect(googleButton, findsOneWidget);
      expect(githubButton, findsOneWidget);
      expect(find.text('My diary'), findsNothing); // el perfil no se abre sin iniciar sesión
    });

    testWidgets('ya con sesión al arrancar: directo al perfil, sin pulsar Login', (tester) async {
      await pumpApp(tester, harness: Harness(auth: FakeAuthService(signedIn: alice)));

      expect(find.text('My diary'), findsOneWidget);
      expect(find.text('Signed in as Alice'), findsOneWidget);
    });

    testWidgets('con sesión y vuelve atrás: Login lleva directamente al perfil', (tester) async {
      await pumpApp(tester, harness: Harness(auth: FakeAuthService(signedIn: alice)));

      await tester.pageBack(); // del perfil de vuelta al saludo
      await tester.pumpAndSettle();
      expect(welcomeText, findsOneWidget);

      await tapAndSettle(tester, loginButton);

      expect(find.text('My diary'), findsOneWidget);
      expect(googleButton, findsNothing); // la página de inicio de sesión se saltó
    });
  });

  group('inicio de sesión con Google y GitHub', () {
    testWidgets('Google: entramos y llegamos al perfil', (tester) async {
      final Harness h = await pumpApp(tester);
      await tapAndSettle(tester, loginButton);

      await tapAndSettle(tester, googleButton);

      expect(h.auth.signInCalls, [SignInProvider.google]);
      expect(find.text('My diary'), findsOneWidget);
      expect(find.text('Signed in as Alice'), findsOneWidget);
    });

    testWidgets('GitHub: entramos y llegamos al perfil', (tester) async {
      final Harness h = await pumpApp(tester);
      h.auth.userToSignIn = noMail; // en una cuenta de GitHub el correo puede estar oculto
      await tapAndSettle(tester, loginButton);

      await tapAndSettle(tester, githubButton);

      expect(h.auth.signInCalls, [SignInProvider.github]);
      expect(find.text('My diary'), findsOneWidget);
      expect(find.text('Signed in as u-gh'), findsOneWidget); // sin nombre ni correo: mostramos el uid
    });

    testWidgets('el resultado de signIn se perdió, pero Firebase dejó entrar: el perfil se abre igualmente', (tester) async {
      final Harness h = await pumpApp(tester);
      h.auth.gate = Completer<void>(); // signIn «no vuelve» nunca
      await tapAndSettle(tester, loginButton);
      await tester.tap(googleButton);
      await tester.pump();

      h.auth.signInExternally(alice); // solo llega el aviso de authStateChanges
      await tester.pumpAndSettle();

      expect(find.text('My diary'), findsOneWidget);
      expect(find.text('Signed in as Alice'), findsOneWidget);
    });

    testWidgets('mientras se inicia sesión: los dos botones están desactivados, y en el pulsado gira el indicador', (tester) async {
      final Harness h = await pumpApp(tester);
      h.auth.gate = Completer<void>();
      await tapAndSettle(tester, loginButton);

      await tester.tap(googleButton);
      await tester.pump(); // un fotograma sin settle: el indicador gira indefinidamente

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // OutlinedButton.icon crea una SUBCLASE de OutlinedButton, y byType no encuentra
      // subclases (compara el tipo exacto): por eso bySubtype.
      final OutlinedButton google = tester.widget(
        find.ancestor(of: googleButton, matching: find.bySubtype<OutlinedButton>()),
      );
      final OutlinedButton github = tester.widget(
        find.ancestor(of: githubButton, matching: find.bySubtype<OutlinedButton>()),
      );
      expect(google.onPressed, isNull);
      expect(github.onPressed, isNull);

      h.auth.gate!.complete(); // «el inicio de sesión terminó»
      await tester.pumpAndSettle();
      expect(find.text('My diary'), findsOneWidget);
      expect(h.auth.signInCalls, hasLength(1)); // no se lanzó un segundo inicio
    });

    testWidgets('cancelación: nos quedamos en silencio en la página de inicio, sin mensaje', (tester) async {
      final Harness h = await pumpApp(tester);
      h.auth.failure = const SignInCancelled();
      await tapAndSettle(tester, loginButton);

      await tapAndSettle(tester, googleButton);

      expect(googleButton, findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('My diary'), findsNothing);
    });

    testWidgets('«correo ocupado por otro método»: mensaje comprensible', (tester) async {
      final Harness h = await pumpApp(tester);
      h.auth.failure = const AccountExistsWithOtherProvider();
      await tapAndSettle(tester, loginButton);

      await tapAndSettle(tester, githubButton);

      expect(find.textContaining('already used with another sign-in method'), findsOneWidget);
      expect(find.text('My diary'), findsNothing);
    });

    testWidgets('sin red: mensaje, los botones vuelven a funcionar', (tester) async {
      final Harness h = await pumpApp(tester);
      h.auth.failure = const AuthNetworkFailure();
      await tapAndSettle(tester, loginButton);

      await tapAndSettle(tester, googleButton);
      expect(find.textContaining('No internet connection'), findsOneWidget);

      h.auth.failure = null; // volvió la red
      await tester.pump(const Duration(seconds: 5)); // el snackbar se va
      await tapAndSettle(tester, googleButton);
      expect(find.text('My diary'), findsOneWidget);
    });
  });

  group('cierre de sesión y protección del perfil', () {
    testWidgets('Log out devuelve al saludo', (tester) async {
      final Harness h = await pumpApp(tester, harness: Harness(auth: FakeAuthService(signedIn: alice)));

      await tapAndSettle(tester, find.byTooltip('Log out'));

      expect(h.auth.signOutCalls, 1);
      expect(welcomeText, findsOneWidget);
      expect(find.text('My diary'), findsNothing);
    });

    testWidgets('tras cerrar sesión, Login vuelve a abrir la página de inicio', (tester) async {
      await pumpApp(tester, harness: Harness(auth: FakeAuthService(signedIn: alice)));
      await tapAndSettle(tester, find.byTooltip('Log out'));

      await tapAndSettle(tester, loginButton);

      expect(googleButton, findsOneWidget);
    });

    testWidgets('el inicio de sesión desapareció solo (token revocado): el perfil se cierra, las ventanas también', (tester) async {
      final Harness h = await pumpApp(tester, harness: Harness(auth: FakeAuthService(signedIn: alice)));
      await tapAndSettle(tester, newEntryButton); // ventana «New diary entry» abierta
      expect(find.text('Dear diary...'), findsOneWidget);

      h.auth.expireSession();
      await tester.pumpAndSettle();

      expect(welcomeText, findsOneWidget);
      expect(find.text('Dear diary...'), findsNothing);
    });
  });
}
