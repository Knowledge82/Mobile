import 'package:material_ui/material_ui.dart';

import 'app_services.dart';
import 'ui/login_page.dart';

// Cuánto se agrandan todos los textos respecto al tamaño estándar de Material.
const double fontSizeFactor = 1.12;

class DiaryApp extends StatelessWidget {
  const DiaryApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    // Todos los textos de la aplicación salen del tema; con fontSizeFactor los agrandamos
    // un poco en un solo sitio (el tamaño del sistema del usuario se aplica además encima).
    final ThemeData base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      useMaterial3: true,
    );
    return MaterialApp(
      title: 'Diary',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(textTheme: base.textTheme.apply(fontSizeFactor: fontSizeFactor)),
      // La primera página es siempre la de inicio de sesión. Si ya hay sesión, ella misma
      // redirige al perfil (ver LoginPage).
      home: LoginPage(services: services),
    );
  }
}
