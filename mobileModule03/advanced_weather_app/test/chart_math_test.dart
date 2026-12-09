// Aritmética del gráfico: funciones puras, se comprueban sin pantalla.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/03-ex03.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_weather_app/ui/chart_math.dart';

void main() {
  group('niceTicks', () {
    test('paso 2 para el rango 3..11', () {
      expect(niceTicks(3, 11), [2, 4, 6, 8, 10, 12]);
    });

    test('los límites se redondean hacia fuera, ceros en medio', () {
      expect(niceTicks(-3.2, 14.8), [-5, 0, 5, 10, 15]);
    });

    test('rango grande: paso 20', () {
      expect(niceTicks(0, 100), [0, 20, 40, 60, 80, 100]);
    });

    test('todos los valores iguales: ventana ±1, sin dividir entre cero', () {
      expect(niceTicks(5, 5), [4, 4.5, 5, 5.5, 6]);
    });

    test('límites al revés funcionan como los normales', () {
      expect(niceTicks(11, 3), niceTicks(3, 11));
    });

    test('valores fraccionarios pequeños: sin «colas» como 0.30000000000000004', () {
      final List<double> ticks = niceTicks(0.0, 0.7);
      for (final double t in ticks) {
        expect(t.toString().length, lessThan(8), reason: '$t');
      }
    });

    test('propiedad: el eje siempre cubre los datos y el paso es igual en todas partes', () {
      const List<(double, double)> ranges = [
        (-12.4, -3.1),
        (0, 0.4),
        (14.2, 14.9),
        (-0.4, 31.7),
        (100, 1300),
      ];
      for (final (double lo, double hi) in ranges) {
        final List<double> ticks = niceTicks(lo, hi);
        expect(ticks.first, lessThanOrEqualTo(lo), reason: '$lo..$hi');
        expect(ticks.last, greaterThanOrEqualTo(hi), reason: '$lo..$hi');
        expect(ticks.length, inInclusiveRange(2, 9), reason: '$lo..$hi');
        final double step = ticks[1] - ticks[0];
        for (int i = 2; i < ticks.length; i++) {
          expect(ticks[i] - ticks[i - 1], closeTo(step, 1e-9), reason: '$lo..$hi');
        }
      }
    });
  });

  group('labelIndices', () {
    test('24 horas en 6 huecos: una de cada cuatro', () {
      expect(labelIndices(24, 6), [0, 4, 8, 12, 16, 20]);
    });

    test('todo cabe: todas las etiquetas', () {
      expect(labelIndices(7, 7), [0, 1, 2, 3, 4, 5, 6]);
      expect(labelIndices(7, 20), [0, 1, 2, 3, 4, 5, 6]);
    });

    test('no cabe: saltando una o dos', () {
      expect(labelIndices(7, 4), [0, 2, 4, 6]);
      expect(labelIndices(7, 3), [0, 3, 6]);
    });

    test('casos límite: vacío y sin espacio', () {
      expect(labelIndices(0, 5), isEmpty);
      expect(labelIndices(5, 0), [0]);
    });
  });

  group('coordenadas', () {
    test('xAt: los puntos extremos en los bordes, un solo punto en el centro', () {
      expect(xAt(0, 5, 40, 200), 40);
      expect(xAt(4, 5, 40, 200), 240);
      expect(xAt(2, 5, 40, 200), 140);
      expect(xAt(0, 1, 40, 200), 140);
    });

    test('yAt: un valor mayor queda más arriba (menor Y), la pantalla crece hacia abajo', () {
      expect(yAt(10, 0, 10, 10, 100), 10); // máximo en el límite superior
      expect(yAt(0, 0, 10, 10, 100), 110); // mínimo en el inferior
      expect(yAt(5, 0, 10, 10, 100), 60);
      expect(yAt(7, 7, 7, 10, 100), 60); // rango cero: en el medio
    });
  });
}
