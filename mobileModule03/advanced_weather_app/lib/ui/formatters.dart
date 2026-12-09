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

const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

// «Saturday». DateTime.weekday: lunes = 1 ... domingo = 7,
// por eso el índice en la lista es weekday - 1. Sin el paquete intl (viene en módulos posteriores).
String formatWeekday(DateTime date) => _weekdays[date.weekday - 1];

// «Sat»: etiqueta corta para el eje del gráfico.
String formatWeekdayShort(DateTime date) => formatWeekday(date).substring(0, 3);

// «5°»: etiqueta del eje de temperaturas (sin «C»: el sitio en el eje es caro).
String formatAxisTemperature(double value) => '${value.round()}°';

String _oneDecimal(double value) {
  final String text = value.toStringAsFixed(1);
  return text == '-0.0' ? '0.0' : text;
}

String _two(int value) => value.toString().padLeft(2, '0');
