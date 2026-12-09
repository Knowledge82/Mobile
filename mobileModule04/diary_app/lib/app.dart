import 'package:material_ui/material_ui.dart';

import 'app_services.dart';
import 'ui/login_page.dart';

class DiaryApp extends StatelessWidget {
  const DiaryApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diary',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
      ),
      // La primera página es siempre la de inicio de sesión. Si ya hay sesión, ella misma
      // redirige al perfil (ver LoginPage).
      home: LoginPage(services: services),
    );
  }
}
