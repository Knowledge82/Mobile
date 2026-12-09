// Aritmética del calendario mensual. Funciones puras, sin Flutter.
//
// Por qué propia y no el paquete table_calendar: sección «Decisiones» de docs/05-ex01.md.

// Inicio del día (00:00 en hora local).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

// Día 1 del mes.
DateTime firstOfMonth(DateTime d) => DateTime(d.year, d.month);

// Desplazamiento de n meses hacia delante (o hacia atrás si n es negativo); devuelve el día 1
// del nuevo mes. DateTime(año, mes + n) «desborda» solo los meses al cruzar el fin de año
// (el mes 13 es enero del año siguiente), así que no hace falta aritmética manual.
DateTime addMonths(DateTime d, int n) => DateTime(d.year, d.month + n);

// Número de días del mes: el día cero del mes siguiente es el último día de este.
int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

// Cuadrícula del mes: lista de semanas de 7 días, empezando por el lunes.
//
// Incluye también las «colas» de los meses vecinos (para que la primera y la última semana
// estén completas), por eso la cuadrícula tiene de 4 a 6 semanas. Los días se devuelven como
// «medianoche en hora local». Se construyen con DateTime(año, mes, día + i), y no sumando
// Duration(days: 1): con el cambio al horario de verano hay días de 23 o 25 horas,
// y sumar 24 horas daría un «desfase de una hora» y un día repetido.
List<List<DateTime>> monthGrid(DateTime month) {
  final DateTime first = firstOfMonth(month);
  final int leading = first.weekday - DateTime.monday; // cuántos días hasta el lunes (0..6)
  final DateTime start = DateTime(first.year, first.month, 1 - leading);

  final int total = leading + daysInMonth(first.year, first.month);
  final int weeks = (total / 7).ceil();

  return [
    for (int w = 0; w < weeks; w++)
      [for (int d = 0; d < 7; d++) DateTime(start.year, start.month, start.day + w * 7 + d)],
  ];
}
