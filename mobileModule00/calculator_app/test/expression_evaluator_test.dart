import 'package:flutter_test/flutter_test.dart';
import 'package:calculator_app/logic/expression_evaluator.dart';

void main() {
  group('evaluate: correct expressions', () {
    // expresión -> número esperado
    const Map<String, double> cases = {
      '1+2': 3,
      '7-10': -3,
      '6*7': 42,
      '7/2': 3.5,
      '1+2*3-5/2': 4.5, // ejemplo del enunciado: * y / tienen prioridad sobre + y -
      '2+3*4': 14,
      '2*3+4': 10,
      '10-4-3': 3, // de izquierda a derecha: (10-4)-3, y no 10-(4-3)
      '100/10/5': 2, // de izquierda a derecha: (100/10)/5
      '1.5+1.5': 3,
      '0.5*4': 2,
      '5.': 5, // punto al final: cinco
      '.5': 0.5, // punto al principio: cero coma cinco
      '007': 7,
      '-5': -5, // número negativo
      '--5': 5, // dos menos seguidos son un más
      '5--3': 8, // 5 - (-3)
      '5*-3': -15,
      '2*-3*-4': 24,
      '59-89+-20/6': -33.333333333333336, // ejemplo de la imagen del enunciado
      '0*5': 0,
      '0/5': 0,
    };

    cases.forEach((String expression, double expected) {
      test(expression, () {
        expect(evaluate(expression), closeTo(expected, 1e-12));
      });
    });

    test('resultado exacto del ejemplo de la imagen del enunciado', () {
      // no closeTo: comprobamos exactamente lo que se ve en la imagen
      expect(evaluate('59-89+-20/6'), -33.333333333333336);
    });

    test('0.1+0.2 es aritmética normal de double', () {
      expect(evaluate('0.1+0.2'), 0.30000000000000004);
    });
  });

  group('evaluate: los errores lanzan CalcError, no se caen', () {
    const List<String> bad = [
      '', // vacío
      '+', '*', '/', // solo un operador
      '+5', '*5', '/5', // no empieza ni por número ni por menos
      '5+', '5*', '5/', '5-', // cortada en un operador
      '5**3', '5//3', '5+*3', '5*/3', '5++3', // dos operadores seguidos
      '.', '..', '1..2', '1.2.3', '0.0.0', // puntos mal puestos
      '1/0', '0/0', '5/0*3', '1/0+1', '5/(0)', // división por cero
      '1 + 2', // los espacios no los aceptamos (la entrada no los crea)
      'abc', '1e5', '1,5', '(1)', // símbolos ajenos
    ];

    for (final String expression in bad) {
      test('"$expression"', () {
        expect(() => evaluate(expression), throwsA(isA<CalcError>()));
      });
    }

    test('un número demasiado largo (desbordamiento de double) es un error', () {
      expect(() => evaluate('9' * 400), throwsA(isA<CalcError>()));
    });

    test('el desbordamiento al multiplicar es un error', () {
      // 1e200 * 1e200 = infinito
      final String big = '1${'0' * 200}';
      expect(() => evaluate('$big*$big'), throwsA(isA<CalcError>()));
    });

    test('números enormes pero finitos se calculan', () {
      final String big = '9' * 300; // unos 1e300: todavía cabe en un double
      expect(evaluate('$big-$big'), 0);
    });
  });

  group('evaluate: resistencia a cadenas «maliciosas»', () {
    test('cien mil menos seguidos no desbordan la pila', () {
      expect(evaluate('${'-' * 100000}5'), 5); // cantidad par de menos
      expect(evaluate('${'-' * 100001}5'), -5); // cantidad impar
    });

    test('una suma muy larga se calcula', () {
      final String sum = List<String>.filled(5000, '1').join('+');
      expect(evaluate(sum), 5000);
    });

    test('números grandes pero admisibles', () {
      expect(evaluate('9999999999999999999*9999999999999'), isPositive);
    });

    test('CalcError se imprime de forma comprensible', () {
      expect(const CalcError('x').toString(), 'CalcError: x');
    });
  });
}
