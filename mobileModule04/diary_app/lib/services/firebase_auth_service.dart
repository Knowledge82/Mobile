import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../models/app_user.dart';
import 'auth_service.dart';

// Inicio de sesión real con Firebase Authentication.
//
// Tanto Google como GitHub van por el MISMO camino: Firebase abre la página de inicio de sesión
// del proveedor (en Android en una pestaña Chrome Custom Tab), el usuario entra y
// Firebase devuelve al usuario que ha entrado. No hace falta el paquete google_sign_in:
// así se entra en el ejemplo oficial de FlutterFire.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(_toAppUser);

  @override
  Future<AppUser> signIn(SignInProvider provider) async {
    final AuthProvider authProvider = switch (provider) {
      SignInProvider.google => GoogleAuthProvider(),
      // Sin este alcance GitHub no entrega el correo privado, y el enunciado exige
      // guardar el correo del usuario en la entrada.
      SignInProvider.github => GithubAuthProvider()..addScope('user:email'),
    };

    try {
      // En la web la ventana de inicio de sesión es una ventana emergente del navegador; en el teléfono es
      // el flujo «nativo» de Firebase (pestaña de Chrome).
      final UserCredential credential = kIsWeb
          ? await _auth.signInWithPopup(authProvider)
          : await _auth.signInWithProvider(authProvider);

      final AppUser? user = _toAppUser(credential.user);
      if (user == null) throw const AuthUnknownFailure('no user returned');
      return user;
    } on FirebaseAuthException catch (e) {
      throw translateAuthError(e.code);
    } on AuthFailure {
      rethrow; // nuestro propio error (arriba): no lo envolvemos otra vez
    } catch (e) {
      // Cualquier otro fallo del plugin (por ejemplo, un error de conversión de datos DESPUÉS de que
      // Firebase ya haya dejado entrar al usuario). En vez de una excepción sin atrapar y botones
      // «muertos», mostramos el texto real en el mensaje: así se ve QUÉ pasó.
      throw AuthUnknownFailure('$e');
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  // Usuario de Firebase -> nuestro AppUser. El correo a veces no está en user.email, sino solo
  // en los datos del proveedor (así en GitHub), por eso buscamos también allí.
  static AppUser? _toAppUser(User? user) {
    if (user == null) return null;
    final String email =
        user.email ??
        user.providerData
            .map((UserInfo info) => info.email)
            .whereType<String>()
            .where((String e) => e.isNotEmpty)
            .firstOrNull ??
        '';
    return AppUser(uid: user.uid, email: email, displayName: user.displayName);
  }
}

// Código de error de Firebase -> nuestro error. Sacado a una función aparte para
// comprobarlo con un test sin crear FirebaseAuthException.
//
// Códigos contrastados con la ayuda de FlutterFire («Error Handling»):
//   web-context-canceled / web-context-cancelled  cerraron la ventana de inicio (Android / iOS)
//   popup-closed-by-user, cancelled-popup-request, redirect-cancelled-by-user  (web)
//   user-cancelled                                no concedieron los permisos pedidos
AuthFailure translateAuthError(String code) {
  switch (code) {
    case 'web-context-canceled':
    case 'web-context-cancelled':
    case 'popup-closed-by-user':
    case 'cancelled-popup-request':
    case 'redirect-cancelled-by-user':
    case 'user-cancelled':
    case 'canceled':
      return const SignInCancelled();
    case 'account-exists-with-different-credential':
      return const AccountExistsWithOtherProvider();
    case 'network-request-failed':
    case 'web-network-request-failed':
      return const AuthNetworkFailure();
    case 'operation-not-allowed':
      return const AuthUnknownFailure('this sign-in method is not enabled in Firebase');
    case 'user-disabled':
      return const AuthUnknownFailure('this account is disabled');
    case 'too-many-requests':
      return const AuthUnknownFailure('too many attempts, wait a bit');
    default:
      return AuthUnknownFailure(code);
  }
}
