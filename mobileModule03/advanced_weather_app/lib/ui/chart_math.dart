import 'dart:math' as math;

// La aritmética del gráfico va aparte del dibujo: son funciones puras (entra un número,
// sale un número), por eso se prueban con tests normales, sin pantalla.

// Valores «bonitos» para las líneas horizontales de la cuadrícula.
//
// Queremos que en el eje haya 2, 4, 6, 8, 10 y no 3.17, 4.61... El paso se elige de la
// serie 1, 2, 5 × 10^k (como cuentan las personas), y los límites se redondean hacia fuera para que
// quepan todos los datos.
//
//   niceTicks(3.0, 11.0)   ->  [2, 4, 6, 8, 10, 12]   (paso 2)
//   niceTicks(-3.2, 14.8)  ->  [-5, 0, 5, 10, 15]     (paso 5, límites hacia fuera)
//   niceTicks(5, 5)        ->  [4, 4.5, 5, 5.5, 6]    (todos los valores iguales: ampliamos)
List<double> niceTicks(double min, double max, {int target = 4}) {
  assert(target >= 1);
  if (max < min) {
    final double t = min;
    min = max;
    max = t;
  }
  if (max - min < 1e-9) {
    // El mismo número: si no, dividimos entre cero. Tomamos una ventana de ±1 a su alrededor.
    min -= 1;
    max += 1;
  }

  final double rough = (max - min) / target; // paso aproximado
  final double magnitude = math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
  final double normalized = rough / magnitude; // en el rango [1, 10)
  final double step =
      (normalized < 1.5 ? 1 : normalized < 3 ? 2 : normalized < 7 ? 5 : 10) * magnitude;

  final double start = (min / step).floor() * step;
  final double end = (max / step).ceil() * step;
  final int count = ((end - start) / step).round();

  // Calculamos start + i * step, y no «sumamos el paso en un bucle»: así los errores
  // de las fracciones binarias (0.1 + 0.2) no se acumulan.
  return [for (int i = 0; i <= count; i++) _clean(start + i * step)];
}

// Quita «colas» como 2.0000000000000004 (resultado de multiplicar el paso por el índice).
double _clean(double value) => double.parse(value.toStringAsFixed(9));

// Qué etiquetas del eje X mostrar para que no se amontonen.
//
// [count] etiquetas en los datos, caben como máximo [maxLabels]. Tomamos una de cada
// step: 24 horas en 6 huecos dan 0, 4, 8, 12, 16, 20.
List<int> labelIndices(int count, int maxLabels) {
  if (count <= 0) return const [];
  final int fit = math.max(1, maxLabels);
  final int step = (count / fit).ceil();
  return [for (int i = 0; i < count; i += step) i];
}

// Coordenada X del punto i-ésimo de [count], si el área de dibujo empieza en [left]
// y tiene anchura [width]. Los puntos extremos quedan en los bordes del área; un solo punto
// va en el centro.
double xAt(int i, int count, double left, double width) =>
    count <= 1 ? left + width / 2 : left + width * i / (count - 1);

// Coordenada Y del valor [value] con el eje de [min] (abajo) a [max] (arriba)
// en un área de dibujo de altura [height] que empieza en [top].
// En coordenadas de pantalla Y crece HACIA ABAJO, por eso un valor mayor da una Y menor.
double yAt(double value, double min, double max, double top, double height) {
  if (max - min < 1e-9) return top + height / 2;
  return top + height * (1 - (value - min) / (max - min));
}
