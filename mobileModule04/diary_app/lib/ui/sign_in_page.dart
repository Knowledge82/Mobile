import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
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

  Future<void> _signIn(SignInProvider provider) async {
    if (_busy != null) return; // un segundo toque mientras va el primero se ignora
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = provider);

    try {
      final user = await widget.services.auth.signIn(provider);
      if (!mounted) return;
      // pushReplacement: la página de inicio de sesión se sustituye por el perfil, por eso «atrás» desde
      // el perfil lleva al saludo, y no a la página de inicio de sesión que ya no hace falta.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => ProfilePage(services: widget.services, user: user),
        ),
      );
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
