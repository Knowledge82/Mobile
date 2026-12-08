import 'package:material_ui/material_ui.dart';

import 'home_page.dart';

void main() {
  runApp(const WeatherApp());
}

// Widget raíz: tema y primera página. Aquí no hay nada más.
class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const HomePage(), // home = primera pantalla
    );
  }
}
