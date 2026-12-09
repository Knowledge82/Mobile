import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:calculator_app/logic/calculator_input.dart';

// "59-89" -> ['5', '9', '-', '8', '9']; "AC" cuenta como un solo botón
List<String> _keys(String text) =>
    RegExp('AC|.').allMatches(text).map((Match m) => m.group(0)!).toList();

// Pulsa los botones uno a uno, partiendo del estado limpio (o de [from])
CalcState run(String keys, {CalcState from = const CalcState()}) {
  CalcState state = from;
  for (final String key in _keys(keys)) {
    state = pressKey(state, key);
  }
  return state;
}

void main() {
  group('estado inicial', () {
    test('en los dos campos hay 0', () {
      const CalcState s = CalcState();
      expect(s.expression, '0');
      expect(s.result, '0');
    });
  });

  group('entrada de dígitos', () {
    test('el primer dígito sustituye el 0 inicial', () {
      expect(run('7').expression, '7');
    });
    test('los dígitos se van añadiendo', () {
      expect(run('123').expression, '123');
    });
    test('0 sobre el 0 inicial sigue siendo un solo 0', () {
      expect(run('0').expression, '0');
      expect(run('000').expression, '0');
    });
    test('los ceros a la izquierda no se acumulan', () {
      expect(run('000123').expression, '123');
      expect(run('5+007').expression, '5+7');
    });
    test('los ceros tras el punto se conservan', () {
      expect(run('0.05').expression, '0.05');
      expect(run('5+0.07').expression, '5+0.07');
    });
    test('un cero dentro del número no se toca', () {
      expect(run('105').expression, '105');
    });
  });

  group('punto decimal', () {
    test('tras el 0 inicial da "0."', () {
      expect(run('.').expression, '0.');
    });
    test('un solo punto por número, los sobrantes se ignoran', () {
      expect(run('1..2').expression, '1.2');
      expect(run('1.2.3').expression, '1.23');
      expect(run('0.0.0').expression, '0.00');
    });
    test('tras un operador se inserta "0."', () {
      expect(run('5+.5').expression, '5+0.5');
      expect(run('5-.').expression, '5-0.');
    });
    test('en un número nuevo el punto vuelve a estar permitido', () {
      expect(run('1.5+2.5').expression, '1.5+2.5');
    });
    test('un punto al final cuenta como entero', () {
      final CalcState s = run('5.=');
      expect(s.expression, '5.');
      expect(s.result, '5');
    });
  });

  group('operadores', () {
    test('un operador tras un número se añade', () {
      expect(run('5+').expression, '5+');
      expect(run('5*3').expression, '5*3');
    });
    test('sobre el 0 inicial, más, multiplicación y división funcionan con el cero', () {
      expect(run('+5').expression, '0+5');
      expect(run('*5').expression, '0*5');
      expect(run('/5').expression, '0/5');
    });
    test('un menos al principio empieza un número negativo', () {
      expect(run('-5').expression, '-5');
    });
    test('un segundo menos al principio se ignora', () {
      expect(run('--5').expression, '-5');
    });
    test('un menos tras un operador es el signo del número', () {
      expect(run('5*-3').expression, '5*-3');
      expect(run('5+-3').expression, '5+-3');
      expect(run('5/-3').expression, '5/-3');
      expect(run('5--3').expression, '5--3');
    });
    test('un tercer menos seguido se ignora', () {
      expect(run('5---').expression, '5--');
    });
    test('tras el signo del número un operador se ignora', () {
      expect(run('5*-+').expression, '5*-');
      expect(run('5*-*').expression, '5*-');
    });
    test('un operador sustituye al anterior', () {
      expect(run('5+*').expression, '5*');
      expect(run('5*/').expression, '5/');
      expect(run('5-+').expression, '5+');
    });
  });

  group('C: borrar el último carácter', () {
    test('borra de carácter en carácter', () {
      expect(run('123C').expression, '12');
      expect(run('12*3C').expression, '12*');
    });
    test('el último carácter se convierte en 0', () {
      expect(run('1C').expression, '0');
      expect(run('-C').expression, '0');
    });
    test('sobre una expresión vacía (inicial) no rompe nada', () {
      expect(run('C').expression, '0');
      expect(run('CCC').expression, '0');
    });
    test('C no toca el resultado', () {
      final CalcState s = run('12*3=C');
      expect(s.expression, '12*');
      expect(s.result, '36');
    });
  });

  group('AC: restablecerlo todo', () {
    test('limpia la expresión y el resultado', () {
      expect(run('12*3=AC'), const CalcState());
    });
    test('sobre una expresión vacía no rompe nada', () {
      expect(run('AC'), const CalcState());
      expect(run('ACAC'), const CalcState());
    });
    test('tras un error devuelve al estado de trabajo', () {
      expect(run('1/0=AC'), const CalcState());
    });
  });

  group('= : resultado', () {
    test('ejemplo del enunciado: prioridades', () {
      final CalcState s = run('1+2*3-5/2=');
      expect(s.expression, '1+2*3-5/2');
      expect(s.result, '4.5');
    });
    test('ejemplo de la imagen del enunciado', () {
      final CalcState s = run('59-89+-20/6=');
      expect(s.expression, '59-89+-20/6');
      expect(s.result, '-33.333333333333336');
    });
    test('un resultado entero sin ".0"', () {
      expect(run('6/3=').result, '2');
      expect(run('1.5*2=').result, '3');
      expect(run('0*5=').result, '0');
    });
    test('un resultado fraccionario', () {
      expect(run('7/2=').result, '3.5');
    });
    test('números negativos', () {
      expect(run('-5=').result, '-5');
      expect(run('5--3=').result, '8');
      expect(run('5*-3=').result, '-15');
      expect(run('3-5=').result, '-2');
    });
    test('= dos veces seguidas da el mismo resultado', () {
      final CalcState once = run('2+3=');
      expect(run('=', from: once), once);
    });
    test('= sobre la expresión inicial', () {
      expect(run('='), const CalcState());
      expect(run('=='), const CalcState());
    });
    test('tras = se puede seguir escribiendo la expresión', () {
      final CalcState s = run('2+3=*4=');
      expect(s.expression, '2+3*4');
      expect(s.result, '14');
    });
  });

  group('matriz «nunca se cae» (de docs/00-ex03.md, sección 6)', () {
    test('división por cero, 0/0, infinito: Error', () {
      expect(run('1/0=').result, errorText);
      expect(run('0/0=').result, errorText);
      expect(run('5/0*3=').result, errorText);
    });
    test('Error no estropea el trabajo posterior', () {
      final CalcState s = run('1/0=');
      expect(run('AC2+2=', from: s).result, '4');
      // y sin AC: el campo del resultado simplemente se sobrescribe con el siguiente "="
      expect(run('C=', from: s).result, '1');
    });
    test('una expresión cortada se calcula sin el operador final', () {
      expect(run('5+=').result, '5');
      expect(run('5*=').result, '5');
      expect(run('5-=').result, '5');
      expect(run('5*-=').result, '5');
      expect(run('-=').result, '0');
    });
    test('una expresión que empieza por un operador', () {
      expect(run('*5=').result, '0');
      expect(run('/5=').result, '0');
      expect(run('+5=').result, '5');
      expect(run('-5=').result, '-5');
    });
    test('la entrada de basura está limitada por las reglas', () {
      expect(run('..').expression, '0.');
      expect(run('1..2').expression, '1.2');
    });
    test('punto al final y =', () {
      expect(run('5.=').result, '5');
    });
    test('C y AC sobre una expresión vacía', () {
      expect(run('C').expression, '0');
      expect(run('AC'), const CalcState());
    });
    test('los números muy grandes no rompen la aplicación', () {
      final CalcState s = run('9999999999999999999*9999999999999=');
      expect(s.result, isNot(errorText));
      expect(double.tryParse(s.result), isNotNull);
    });
    test('una expresión larga dentro del límite se calcula', () {
      // 20 nueves * 20 nueves: unos 1e40, un número finito
      final CalcState s = run('${'9' * 20}*${'9' * 20}=');
      expect(s.result, isNot(errorText));
      expect(double.tryParse(s.result), isNotNull);
    });
    test('una entrada muy larga está limitada', () {
      final CalcState digits = run('1' * 500);
      expect(digits.expression.length, maxExpressionLength);
      final CalcState mixed = run('1+' * 500);
      expect(mixed.expression.length, lessThanOrEqualTo(maxExpressionLength));
    });
    test('tras el límite, C vuelve a permitir la entrada', () {
      final CalcState full = run('1' * 500);
      expect(run('C', from: full).expression.length, maxExpressionLength - 1);
      expect(run('C2', from: full).expression.endsWith('2'), isTrue);
    });
    test('ceros a la izquierda', () {
      expect(run('000123').expression, '123');
      expect(run('0.0.0').expression, '0.00');
    });
    test('un botón desconocido no cambia nada', () {
      const CalcState s = CalcState(expression: '5+', result: '7');
      expect(pressKey(s, 'x'), s);
      expect(pressKey(s, ''), s);
      expect(pressKey(s, '12'), s);
    });

    test('una expresión vacía (no debería darse) no tumba la entrada', () {
      const CalcState empty = CalcState(expression: '', result: '0');
      for (final String key in const <String>[
        '0',
        '1',
        '.',
        '+',
        '-',
        '*',
        '/',
        'C',
        'AC',
        '=',
      ]) {
        expect(() => pressKey(empty, key), returnsNormally);
      }
      expect(pressKey(empty, '-').expression, '-');
      expect(pressKey(empty, '+').expression, '0+');
    });
  });

  group('calculate y formatNumber', () {
    test('calculate no lanza excepciones', () {
      for (final String e in [
        '',
        '+',
        '5+',
        '1/0',
        '1..2',
        '(1)',
        'abc',
        '--',
      ]) {
        expect(() => calculate(e), returnsNormally);
      }
    });
    test('calculate: lo que queda vacío tras limpiar la cola da 0', () {
      expect(calculate(''), '0');
      expect(calculate('-'), '0');
      expect(calculate('+*'), '0');
    });
    test('formatNumber', () {
      expect(formatNumber(6.0), '6');
      expect(formatNumber(-0.0), '0');
      expect(formatNumber(4.5), '4.5');
      expect(formatNumber(-33.333333333333336), '-33.333333333333336');
      expect(formatNumber(123456789012345), '123456789012345');
      expect(formatNumber(1e15), '1000000000000000');
    });
  });

  group('CalcState', () {
    test('igualdad por valor', () {
      expect(
        const CalcState(expression: '1', result: '2'),
        const CalcState(expression: '1', result: '2'),
      );
      expect(
        const CalcState(expression: '1', result: '2'),
        isNot(const CalcState(expression: '1', result: '3')),
      );
      expect(
        const CalcState(expression: '1', result: '2').hashCode,
        const CalcState(expression: '1', result: '2').hashCode,
      );
    });
    test('toString se lee bien', () {
      expect(
        const CalcState().toString(),
        'CalcState(expression: 0, result: 0)',
      );
    });
  });

  group('pulsaciones aleatorias (fuzz): los invariantes siempre se cumplen', () {
    // La misma semilla: el test es reproducible. 20 000 pulsaciones de botones aleatorios.
    test('ni excepciones, ni violación de las reglas de entrada', () {
      final Random random = Random(42);
      const List<String> keys = [
        '0',
        '1',
        '2',
        '3',
        '4',
        '5',
        '6',
        '7',
        '8',
        '9',
        '.',
        '+',
        '-',
        '*',
        '/',
        'C',
        'AC',
        '=',
      ];
      CalcState state = const CalcState();

      for (int i = 0; i < 20000; i++) {
        final String key = keys[random.nextInt(keys.length)];
        state = pressKey(state, key); // no debe lanzar

        final String e = state.expression;
        final String why = 'tras $i pulsaciones, último botón "$key": $state';

        expect(e, isNotEmpty, reason: why);
        expect(e.length, lessThanOrEqualTo(maxExpressionLength), reason: why);
        expect(RegExp(r'^[0-9+\-*/.]+$').hasMatch(e), isTrue, reason: why);
        // no más de un punto por número
        expect(RegExp(r'\.[0-9]*\.').hasMatch(e), isFalse, reason: why);
        // el número no empieza por punto
        expect(RegExp(r'(^|[+\-*/])\.').hasMatch(e), isFalse, reason: why);
        // no hay ceros a la izquierda del tipo 007
        expect(RegExp(r'(^|[+\-*/])0[0-9]').hasMatch(e), isFalse, reason: why);
        // tras un operador no puede ir + * / (solo el menos como signo del número)
        expect(RegExp(r'[+\-*/][+*/]').hasMatch(e), isFalse, reason: why);
        // no más de dos menos seguidos y no "--" al principio
        expect(e.contains('---'), isFalse, reason: why);
        expect(e.startsWith('--'), isFalse, reason: why);

        final String r = state.result;
        expect(
          r == errorText || double.tryParse(r) != null,
          isTrue,
          reason: why,
        );
      }
    });
  });
}
