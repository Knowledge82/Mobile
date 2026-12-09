// Convierte números y fechas en texto para la pantalla. Aparte de los widgets, para que
// se pueda comprobar con tests sin interfaz.

// «12.3°C». Redondeamos a décimas; «-0.0» (así se ve -0.04) se muestra como «0.0».
String formatTemperature(double value) => '${_oneDecimal(value)}°C';

// «10.5 km/h».
String formatWind(double value) => '${_oneDecimal(value)} km/h';

// «08:00».
String formatHour(DateTime time) => '${_two(time.hour)}:${_two(time.minute)}';

// «2026-11-28» (formato ISO: inequívoco y ordenable; los bonitos «Sat, 28 Nov»
// requerirían el paquete intl, eso es el módulo 03).
String formatDate(DateTime date) =>
    '${date.year}-${_two(date.month)}-${_two(date.day)}';

String _oneDecimal(double value) {
  final String text = value.toStringAsFixed(1);
  return text == '-0.0' ? '0.0' : text;
}

String _two(int value) => value.toString().padLeft(2, '0');
