import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import 'profile_page.dart';

// «Página de autenticación»: elegir el método de inicio de sesión, Google o GitHub.
// El inicio de sesión lo hace AuthService (Firebase abrirá la página del proveedor).
class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.services});

  final AppServices services;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  // Con qué método entramos ahora (null: no pasa nada).
  SignInProvider? _busy;

  // Escuchamos QUIÉN ha entrado (authStateChanges), y no solo el resultado de signIn: la fuente de
  // verdad es el estado de Firebase. Si el resultado de signIn se pierde (la actividad del navegador
  // se cerró, el plugin falló al convertir datos), el usuario ya está dentro y la página debe
  // abrir el perfil de todos modos.
  StreamSubscription<AppUser?>? _authSubscription;
  bool _profileOpened = false; // el perfil se abre una sola vez, aunque lleguen dos avisos

  @override
  void initState() {
    super.initState();
    _authSubscription = widget.services.auth.authStateChanges().listen((AppUser? user) {
      if (user != null) _openProfile(user);
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _openProfile(AppUser user) {
    if (_profileOpened || !mounted) return;
    _profileOpened = true;
    // pushReplacement: la página de inicio de sesión se sustituye por el perfil, por eso «atrás» desde
    // el perfil no vuelve aquí.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ProfilePage(services: widget.services, user: user),
      ),
    );
  }

  Future<void> _signIn(SignInProvider provider) async {
    if (_busy != null) return; // un segundo toque mientras va el primero se ignora
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = provider);

    try {
      final user = await widget.services.auth.signIn(provider);
      _openProfile(user); // si el aviso de authStateChanges llegó antes, aquí no se hace nada
    } on SignInCancelled {
      // Cerró la ventana de inicio de sesión: no es un error, no mostramos nada.
    } on AuthFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool busy = _busy != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Welcome',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Log in to your account to continue.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  _ProviderButton(
                    label: 'Continue with Google',
                    icon: Icons.account_circle,
                    loading: _busy == SignInProvider.google,
                    onPressed: busy ? null : () => _signIn(SignInProvider.google),
                  ),
                  const SizedBox(height: 12),
                  _ProviderButton(
                    label: 'Continue with GitHub',
                    icon: Icons.code,
                    loading: _busy == SignInProvider.github,
                    onPressed: busy ? null : () => _signIn(SignInProvider.github),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.label,
    required this.icon,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool loading; // en ESTE botón gira el indicador
  final VoidCallback? onPressed; // null: el botón está gris y no se puede pulsar

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: loading
          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(icon),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(label),
      ),
    );
  }
}
