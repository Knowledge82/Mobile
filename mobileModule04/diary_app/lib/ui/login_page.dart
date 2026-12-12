import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../models/app_user.dart';
import 'profile_page.dart';
import 'sign_in_page.dart';

// Ruta de la imagen con follaje (declarada en pubspec.yaml, sección assets).
const String leavesAsset = 'assets/images/leaves.jpg';

// Página de inicio: saludo y botón «Login».
//
//   * botón Login: si el usuario ya ha entrado, lleva directamente al perfil,
//     si no, abre la página de inicio de sesión (Google o GitHub);
//   * al arrancar: si ya hay sesión (se conservó el inicio anterior), la página
//     pasa sola al perfil, sin obligar a pulsar el botón.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.services});

  final AppServices services;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  void initState() {
    super.initState();
    _redirectIfSignedIn();
  }

  // El flujo authStateChanges envía enseguida el estado actual. Tomamos solo
  // el primer valor: después del estado se encargan otras pantallas.
  Future<void> _redirectIfSignedIn() async {
    final AppUser? user = await widget.services.auth.authStateChanges().first;
    if (!mounted || user == null) return;
    _openProfile(user);
  }

  void _openProfile(AppUser user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ProfilePage(services: widget.services, user: user),
      ),
    );
  }

  void _onLoginPressed() {
    final AppUser? user = widget.services.auth.currentUser;
    if (user != null) {
      _openProfile(user); // ya ha entrado: directo al diario
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => SignInPage(services: widget.services),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8EE),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Follaje arriba. Si la imagen se pierde, queda un fondo claro liso.
          Image.asset(
            leavesAsset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            excludeFromSemantics: true,
            errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
                const SizedBox.shrink(),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                // Placa clara (92% de opacidad) bajo el texto: el follaje no impide
                // leer ni en una pantalla alta ni en horizontal, donde ocupa más espacio.
                // La sombra suave la despega del fondo.
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
                  decoration: BoxDecoration(
                    color: const Color(0xEBF4F8EE),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 28,
                        spreadRadius: 1,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Diary',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: const Color(0xFF1B5E20),
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 32),
                      FilledButton(
                        onPressed: _onLoginPressed,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                          child: Text('Login'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
