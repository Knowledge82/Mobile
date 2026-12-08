import 'package:material_ui/material_ui.dart';

import 'home_page.dart';

void main() {
  runApp(const WeatherApp());
}

// Корневой виджет: тема и первая страница. Больше здесь ничего нет.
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
      home: const HomePage(), // home = первый экран
    );
  }
}
