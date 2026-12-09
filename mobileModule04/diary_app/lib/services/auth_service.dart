import '../models/app_user.dart';

// Con qué se inicia sesión. El enunciado exige Google o GitHub.
enum SignInProvider {
  google('Google'),
  github('GitHub');

  const SignInProvider(this.label);

  final String label;
}

// Qué puede salir mal al iniciar sesión. sealed: el compilador obliga a tener en cuenta TODOS los tipos
// en el switch (igual que WeatherFailure en el módulo 02).
sealed class AuthFailure implements Exception {
  const AuthFailure(this.message);

  // Frase para el usuario (en inglés: es el idioma de la interfaz de la app).
  final String message;

  @override
  String toString() => message;
}

// El usuario cerró la ventana de inicio de sesión o pulsó «atrás». Esto NO es un error:
// no hay que mostrar ningún mensaje.
class SignInCancelled extends AuthFailure {
  const SignInCancelled() : super('Sign-in was cancelled.');
}

// Ese correo ya está registrado con OTRO método de inicio de sesión (por ejemplo, entraste
// con Google y ahora pulsaste GitHub con el mismo correo). Firebase por defecto
// permite una cuenta por correo.
class AccountExistsWithOtherProvider extends AuthFailure {
  const AccountExistsWithOtherProvider()
    : super(
        'This email is already used with another sign-in method. '
        'Try the other button (Google or GitHub).',
      );
}

class AuthNetworkFailure extends AuthFailure {
  const AuthNetworkFailure()
    : super('No internet connection. Check your network and try again.');
}

class AuthUnknownFailure extends AuthFailure {
  const AuthUnknownFailure([String details = ''])
    : super(details == '' ? 'Sign-in failed. Please try again.' : 'Sign-in failed: $details');
}

// Entrar y salir. La interfaz describe QUÉ necesitan las pantallas, y no CÓMO lo hace Firebase.
abstract interface class AuthService {
  // Quién ha iniciado sesión ahora mismo (null: nadie). Firebase restaura la sesión solo,
  // por eso tras reiniciar la app aquí ya estará el usuario anterior.
  AppUser? get currentUser;

  // Flujo «quién ha entrado»: envía enseguida el estado actual y luego cada cambio
  // (inicio de sesión, cierre, revocación de acceso).
  Stream<AppUser?> authStateChanges();

  // Iniciar sesión con el método elegido. Lanza AuthFailure (incluido SignInCancelled).
  Future<AppUser> signIn(SignInProvider provider);

  Future<void> signOut();
}
