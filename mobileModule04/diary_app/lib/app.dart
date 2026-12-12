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
    final ThemeData theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      useMaterial3: true,
    );
    return MaterialApp(
      title: 'Diary',
      debugShowCheckedModeBanner: false,
      theme: theme,
      // Todos los textos un poco más grandes, en un solo sitio: multiplicamos el factor de
      // texto de MediaQuery. Se suma al tamaño de letra que el usuario eligió en el sistema.
      // (TextTheme.apply(fontSizeFactor) no sirve aquí: los tamaños del tema aún no están
      // resueltos y salta una aserción.)
      builder: (BuildContext context, Widget? child) {
        final MediaQueryData media = MediaQuery.of(context);
        final double system = media.textScaler.scale(14) / 14;
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(system * fontSizeFactor)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      // La primera página es siempre la de inicio de sesión. Si ya hay sesión, ella misma
      // redirige al perfil (ver LoginPage).
      home: LoginPage(services: services),
    );
  }
}
