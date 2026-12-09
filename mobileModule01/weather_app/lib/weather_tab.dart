import 'package:material_ui/material_ui.dart';

// Las tres pestañas de la aplicación. El orden de las constantes = el orden
// de las pestañas en pantalla y el índice en el TabController
// (currently = 0, today = 1, weekly = 2).
enum WeatherTab {
  currently('Currently', Icons.wb_sunny_outlined),
  today('Today', Icons.today_outlined),
  weekly('Weekly', Icons.calendar_month_outlined);

  const WeatherTab(this.title, this.icon);

  final String title;
  final IconData icon;
}
