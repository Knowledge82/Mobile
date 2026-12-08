// SNAPSHOT DE LA ETAPA ex00 (módulo 01): todo el código en un solo archivo
// lib/main.dart.
//
// Qué hace: AppBar con campo de búsqueda y botón (todavía no hacen nada),
// barra inferior con tres pestañas, cambio por pulsación y por deslizamiento,
// y en cada pestaña solo su nombre. No hay estado en absoluto.
//
// El archivo está en docs/code/ como referencia y NO forma parte de ningún
// proyecto: para probar la etapa, cópielo a weather_app/lib/main.dart
// (y quite temporalmente el resto de archivos de lib/, harán falta en ex01).
// Detalles: docs/01-ex00.md.

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const WeatherApp());
}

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
      home: const HomePage(),
    );
  }
}

// Nombres e iconos de las tres pestañas. El orden = el orden en pantalla.
enum WeatherTab {
  currently('Currently', Icons.wb_sunny_outlined),
  today('Today', Icons.today_outlined),
  weekly('Weekly', Icons.calendar_month_outlined);

  const WeatherTab(this.title, this.icon);

  final String title;
  final IconData icon;
}

// Todavía no hay estado, por eso StatelessWidget.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final TabBar tabBar = TabBar(
      dividerColor: Colors.transparent,
      tabs: [
        for (final WeatherTab tab in WeatherTab.values)
          Tab(icon: Icon(tab.icon), text: tab.title),
      ],
    );

    return DefaultTabController(
      length: WeatherTab.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const TextField(
            decoration: InputDecoration(
              hintText: 'Search location...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.my_location),
              tooltip: 'Geolocation',
              onPressed: () {}, // marcador: empezará a funcionar en ex01
            ),
          ],
        ),
        body: TabBarView(
          children: [
            for (final WeatherTab tab in WeatherTab.values)
              Center(
                child: Text(
                  tab.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
          ],
        ),
        bottomNavigationBar: BottomAppBar(
          height: tabBar.preferredSize.height,
          padding: EdgeInsets.zero,
          child: tabBar,
        ),
      ),
    );
  }
}
