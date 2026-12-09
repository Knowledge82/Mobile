// ex01 (agenda): aritmética del calendario. Detalles: docs/05-ex01.md.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/05-ex00.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_diary_app/logic/calendar_math.dart';

void main() {
  group('daysInMonth', () {
    test('meses normales', () {
      expect(daysInMonth(2026, 11), 30);
      expect(daysInMonth(2026, 12), 31); // diciembre: «el mes siguiente» es enero del año siguiente
      expect(daysInMonth(2026, 1), 31);
    });

    test('febrero: año bisiesto y normal', () {
      expect(daysInMonth(2024, 2), 29);
      expect(daysInMonth(2026, 2), 28);
      expect(daysInMonth(2100, 2), 28); // 2100 no es bisiesto (se divide entre 100, pero no entre 400)
      expect(daysInMonth(2000, 2), 29);
    });
  });

  group('addMonths', () {
    test('hacia delante y hacia atrás dentro del año', () {
      expect(addMonths(DateTime(2026, 5, 17), 1), DateTime(2026, 6));
      expect(addMonths(DateTime(2026, 5, 17), -2), DateTime(2026, 3));
    });

    test('cruzando el fin de año', () {
      expect(addMonths(DateTime(2026, 12, 31), 1), DateTime(2027, 1));
      expect(addMonths(DateTime(2026, 1, 15), -1), DateTime(2025, 12));
      expect(addMonths(DateTime(2026, 11), 14), DateTime(2028, 1));
    });

    test('31 de enero más un mes no «salta» a marzo', () {
      // Si sumáramos al día, 31 de enero + 1 mes daría el 3 de marzo. Siempre
      // devolvemos el día 1 del mes, por eso ese error no existe.
      expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2));
    });
  });

  group('monthGrid', () {
    test('noviembre de 2026: seis semanas, del 26 de octubre al 6 de diciembre', () {
      final List<List<DateTime>> grid = monthGrid(DateTime(2026, 11, 15));

      expect(grid, hasLength(6)); // el 1 de noviembre de 2026 es domingo: 6 días de cola + 30 = 36 celdas -> 6 semanas
      expect(grid.first.first, DateTime(2026, 10, 26)); // lunes
      expect(grid.last.last, DateTime(2026, 12, 6)); // domingo
    });

    test('febrero de 2027 empieza en lunes y cabe en cuatro semanas', () {
      final List<List<DateTime>> grid = monthGrid(DateTime(2027, 2));

      expect(grid, hasLength(4));
      expect(grid.first.first, DateTime(2027, 2, 1));
      expect(grid.last.last, DateTime(2027, 2, 28));
    });

    test('cada semana tiene siete días, la primera celda es lunes', () {
      for (int m = 1; m <= 12; m++) {
        for (final List<DateTime> week in monthGrid(DateTime(2026, m))) {
          expect(week, hasLength(7), reason: 'mes $m');
          expect(week.first.weekday, DateTime.monday, reason: 'mes $m');
          expect(week.last.weekday, DateTime.sunday, reason: 'mes $m');
        }
      }
    });

    test('todos los días del mes aparecen exactamente una vez', () {
      for (int m = 1; m <= 12; m++) {
        final List<DateTime> inMonth = [
          for (final List<DateTime> week in monthGrid(DateTime(2026, m)))
            for (final DateTime d in week)
              if (d.month == m) d,
        ];

        expect(inMonth, hasLength(daysInMonth(2026, m)), reason: 'mes $m');
        expect(inMonth.map((d) => d.day).toSet(), hasLength(daysInMonth(2026, m)), reason: 'mes $m');
      }
    });

    test('los días van seguidos sin saltos ni repeticiones (también alrededor del cambio al horario de verano)', () {
      // Marzo de 2026: en Europa el cambio al horario de verano es el 29 de marzo. Si los días
      // se construyeran sumando 24 horas, un día podría repetirse o perderse.
      for (final DateTime month in [DateTime(2026, 3), DateTime(2026, 10), DateTime(2026, 11)]) {
        final List<DateTime> days = [for (final List<DateTime> w in monthGrid(month)) ...w];
        for (int i = 1; i < days.length; i++) {
          final DateTime p = days[i - 1];
          expect(days[i].year == DateTime(p.year, p.month, p.day + 1).year, isTrue);
          expect(days[i].month, DateTime(p.year, p.month, p.day + 1).month, reason: '$month, $i');
          expect(days[i].day, DateTime(p.year, p.month, p.day + 1).day, reason: '$month, $i');
        }
      }
    });

    test('diciembre: la cola pasa a enero del año siguiente', () {
      final List<List<DateTime>> grid = monthGrid(DateTime(2026, 12));

      expect(grid.last.last.year >= 2026, isTrue);
      expect(grid.expand((w) => w).any((d) => d == DateTime(2027, 1, 1)), isTrue);
    });
  });

  test('dateOnly y firstOfMonth descartan lo que sobra', () {
    expect(dateOnly(DateTime(2026, 11, 28, 23, 59, 59)), DateTime(2026, 11, 28));
    expect(firstOfMonth(DateTime(2026, 11, 28, 23)), DateTime(2026, 11));
  });
}
