import 'package:material_ui/material_ui.dart';

// Icono según el código de tiempo WMO (el mismo código que se convierte en texto en
// describeWeatherCode). Los iconos salen de la fuente integrada Material Icons:
// ni imágenes, ni paquetes, ni licencias, y escalan como texto.
//
// [isDay] solo hace falta para el cielo despejado: de día sol, de noche luna.
IconData weatherIcon(int code, {bool isDay = true}) => switch (code) {
  0 || 1 => isDay ? Icons.wb_sunny : Icons.nights_stay,
  2 => Icons.wb_cloudy,
  3 => Icons.cloud,
  45 || 48 => Icons.foggy,
  51 || 53 || 55 || 56 || 57 => Icons.grain, // llovizna
  61 || 63 || 65 || 66 || 67 || 80 || 81 || 82 => Icons.water_drop, // lluvia
  71 || 73 || 75 || 77 || 85 || 86 => Icons.ac_unit, // nieve
  95 || 96 || 97 || 99 => Icons.thunderstorm,
  _ => Icons.help_outline, // código desconocido: no fallamos, mostramos «?»
};

// Color del icono: el sol amarillo, la luna pálida, lo demás claro.
// Colores elegidos para el fondo oscuro (el contraste importa más que el «realismo»).
Color weatherIconColor(int code, {bool isDay = true}) => switch (code) {
  0 || 1 => isDay ? const Color(0xFFFFC857) : const Color(0xFFCFD8FF),
  _ => const Color(0xFFE8F1FF),
};
