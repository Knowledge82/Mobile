// Traducción de los códigos de error de Firebase Auth a los nuestros. Detalles: docs/04-ex00.md.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/04-ex00.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_diary_app/services/auth_service.dart';
import 'package:advanced_diary_app/services/firebase_auth_service.dart';

void main() {
  test('cerró la ventana de inicio: cancelación, no error (todas las plataformas)', () {
    for (final String code in [
      'web-context-canceled', // Android
      'web-context-cancelled', // iOS
      'popup-closed-by-user', // web
      'cancelled-popup-request',
      'redirect-cancelled-by-user',
      'user-cancelled',
      'canceled',
    ]) {
      expect(translateAuthError(code), isA<SignInCancelled>(), reason: code);
    }
  });

  test('el correo ya está en uso con otro método de inicio de sesión', () {
    expect(
      translateAuthError('account-exists-with-different-credential'),
      isA<AccountExistsWithOtherProvider>(),
    );
  });

  test('sin red', () {
    expect(translateAuthError('network-request-failed'), isA<AuthNetworkFailure>());
    expect(translateAuthError('web-network-request-failed'), isA<AuthNetworkFailure>());
  });

  test('lo demás: un mensaje comprensible, no el vacío', () {
    for (final String code in ['operation-not-allowed', 'user-disabled', 'too-many-requests', 'strange-code']) {
      final AuthFailure failure = translateAuthError(code);
      expect(failure, isA<AuthUnknownFailure>(), reason: code);
      expect(failure.message, isNotEmpty, reason: code);
    }
    expect(translateAuthError('strange-code').message, contains('strange-code'));
  });

  test('cada error tiene un mensaje para personas', () {
    for (final AuthFailure f in const [
      SignInCancelled(),
      AccountExistsWithOtherProvider(),
      AuthNetworkFailure(),
      AuthUnknownFailure(),
    ]) {
      expect(f.message, isNotEmpty);
    }
  });
}
