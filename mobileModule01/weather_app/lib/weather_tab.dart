import 'package:material_ui/material_ui.dart';

// Las tres pestañas de la aplicación. El orden de las constantes = el orden
// de las pestañas en pantalla y el índice en el TabController
// (currently = 0, today = 1, weekly = 2).
//
// Enum con campos (enhanced enum, Dart 2.17+): el nombre y el icono están
// junto a la propia pestaña y no en tres listas distintas, que es fácil
// desincronizar.
enum WeatherTab {
  currently('Currently', Icons.wb_sunny_outlined),
  today('Today', Icons.today_outlined),
  weekly('Weekly', Icons.calendar_month_outlined);

  const WeatherTab(this.title, this.icon);

  final String title;
  final IconData icon;
}
