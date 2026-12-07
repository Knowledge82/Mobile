import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:calculator_app/logic/calculator_input.dart';

// "59-89" -> ['5', '9', '-', '8', '9']; "AC" считается одной кнопкой
List<String> _keys(String text) =>
    RegExp('AC|.').allMatches(text).map((Match m) => m.group(0)!).toList();

// Нажимает кнопки по очереди, начиная с чистого состояния (или с [from])
CalcState run(String keys, {CalcState from = const CalcState()}) {
  CalcState state = from;
  for (final String key in _keys(keys)) {
    state = pressKey(state, key);
  }
  return state;
}

void main() {
  group('начальное состояние', () {
    test('в обоих полях 0', () {
      const CalcState s = CalcState();
      expect(s.expression, '0');
      expect(s.result, '0');
    });
  });

  group('ввод цифр', () {
    test('первая цифра заменяет начальный 0', () {
      expect(run('7').expression, '7');
    });
    test('цифры дописываются', () {
      expect(run('123').expression, '123');
    });
    test('0 на начальном 0 остаётся одним 0', () {
      expect(run('0').expression, '0');
      expect(run('000').expression, '0');
    });
    test('ведущие нули не копятся', () {
      expect(run('000123').expression, '123');
      expect(run('5+007').expression, '5+7');
    });
    test('нули после точки сохраняются', () {
      expect(run('0.05').expression, '0.05');
      expect(run('5+0.07').expression, '5+0.07');
    });
    test('ноль внутри числа не трогаем', () {
      expect(run('105').expression, '105');
    });
  });

  group('десятичная точка', () {
    test('после начального 0 даёт "0."', () {
      expect(run('.').expression, '0.');
    });
    test('одна точка в числе, лишние игнорируются', () {
      expect(run('1..2').expression, '1.2');
      expect(run('1.2.3').expression, '1.23');
      expect(run('0.0.0').expression, '0.00');
    });
    test('после оператора вставляется "0."', () {
      expect(run('5+.5').expression, '5+0.5');
      expect(run('5-.').expression, '5-0.');
    });
    test('в новом числе точка снова разрешена', () {
      expect(run('1.5+2.5').expression, '1.5+2.5');
    });
    test('точка в конце считается как целое', () {
      final CalcState s = run('5.=');
      expect(s.expression, '5.');
      expect(s.result, '5');
    });
  });

  group('операторы', () {
    test('оператор после числа дописывается', () {
      expect(run('5+').expression, '5+');
      expect(run('5*3').expression, '5*3');
    });
    test('на начальном 0 плюс, умножение и деление работают с нулём', () {
      expect(run('+5').expression, '0+5');
      expect(run('*5').expression, '0*5');
      expect(run('/5').expression, '0/5');
    });
    test('минус в начале начинает отрицательное число', () {
      expect(run('-5').expression, '-5');
    });
    test('второй минус в начале игнорируется', () {
      expect(run('--5').expression, '-5');
    });
    test('минус после оператора это знак числа', () {
      expect(run('5*-3').expression, '5*-3');
      expect(run('5+-3').expression, '5+-3');
      expect(run('5/-3').expression, '5/-3');
      expect(run('5--3').expression, '5--3');
    });
    test('третий минус подряд игнорируется', () {
      expect(run('5---').expression, '5--');
    });
    test('после знака числа оператор игнорируется', () {
      expect(run('5*-+').expression, '5*-');
      expect(run('5*-*').expression, '5*-');
    });
    test('оператор заменяет предыдущий', () {
      expect(run('5+*').expression, '5*');
      expect(run('5*/').expression, '5/');
      expect(run('5-+').expression, '5+');
    });
  });

  group('C: удалить последний символ', () {
    test('удаляет по одному символу', () {
      expect(run('123C').expression, '12');
      expect(run('12*3C').expression, '12*');
    });
    test('последний символ превращается в 0', () {
      expect(run('1C').expression, '0');
      expect(run('-C').expression, '0');
    });
    test('на пустом (начальном) выражении ничего не ломает', () {
      expect(run('C').expression, '0');
      expect(run('CCC').expression, '0');
    });
    test('результат C не трогает', () {
      final CalcState s = run('12*3=C');
      expect(s.expression, '12*');
      expect(s.result, '36');
    });
  });

  group('AC: сбросить всё', () {
    test('очищает выражение и результат', () {
      expect(run('12*3=AC'), const CalcState());
    });
    test('на пустом выражении ничего не ломает', () {
      expect(run('AC'), const CalcState());
      expect(run('ACAC'), const CalcState());
    });
    test('после ошибки возвращает в рабочее состояние', () {
      expect(run('1/0=AC'), const CalcState());
    });
  });

  group('= : результат', () {
    test('пример из сабжа: приоритеты', () {
      final CalcState s = run('1+2*3-5/2=');
      expect(s.expression, '1+2*3-5/2');
      expect(s.result, '4.5');
    });
    test('пример с картинки сабжа', () {
      final CalcState s = run('59-89+-20/6=');
      expect(s.expression, '59-89+-20/6');
      expect(s.result, '-33.333333333333336');
    });
    test('целый результат без ".0"', () {
      expect(run('6/3=').result, '2');
      expect(run('1.5*2=').result, '3');
      expect(run('0*5=').result, '0');
    });
    test('дробный результат', () {
      expect(run('7/2=').result, '3.5');
    });
    test('отрицательные числа', () {
      expect(run('-5=').result, '-5');
      expect(run('5--3=').result, '8');
      expect(run('5*-3=').result, '-15');
      expect(run('3-5=').result, '-2');
    });
    test('= два раза подряд даёт тот же результат', () {
      final CalcState once = run('2+3=');
      expect(run('=', from: once), once);
    });
    test('= на начальном выражении', () {
      expect(run('='), const CalcState());
      expect(run('=='), const CalcState());
    });
    test('после = можно продолжать вводить выражение', () {
      final CalcState s = run('2+3=*4=');
      expect(s.expression, '2+3*4');
      expect(s.result, '14');
    });
  });

  group('матрица «никогда не падает» (из docs/00-ex03.md, раздел 6)', () {
    test('деление на ноль, 0/0, бесконечность: Error', () {
      expect(run('1/0=').result, errorText);
      expect(run('0/0=').result, errorText);
      expect(run('5/0*3=').result, errorText);
    });
    test('Error не ломает дальнейшую работу', () {
      final CalcState s = run('1/0=');
      expect(run('AC2+2=', from: s).result, '4');
      // и без AC: поле результата просто перезаписывается следующим "="
      expect(run('C=', from: s).result, '1');
    });
    test('оборванное выражение считается без хвостового оператора', () {
      expect(run('5+=').result, '5');
      expect(run('5*=').result, '5');
      expect(run('5-=').result, '5');
      expect(run('5*-=').result, '5');
      expect(run('-=').result, '0');
    });
    test('выражение, начатое с оператора', () {
      expect(run('*5=').result, '0');
      expect(run('/5=').result, '0');
      expect(run('+5=').result, '5');
      expect(run('-5=').result, '-5');
    });
    test('ввод мусора ограничен правилами', () {
      expect(run('..').expression, '0.');
      expect(run('1..2').expression, '1.2');
    });
    test('точка в конце и =', () {
      expect(run('5.=').result, '5');
    });
    test('C и AC на пустом выражении', () {
      expect(run('C').expression, '0');
      expect(run('AC'), const CalcState());
    });
    test('очень большие числа не ломают приложение', () {
      final CalcState s = run('9999999999999999999*9999999999999=');
      expect(s.result, isNot(errorText));
      expect(double.tryParse(s.result), isNotNull);
    });
    test('длинное выражение в пределах предела считается', () {
      // 20 девяток * 20 девяток: около 1e40, конечное число
      final CalcState s = run('${'9' * 20}*${'9' * 20}=');
      expect(s.result, isNot(errorText));
      expect(double.tryParse(s.result), isNotNull);
    });
    test('очень длинный ввод ограничен', () {
      final CalcState digits = run('1' * 500);
      expect(digits.expression.length, maxExpressionLength);
      final CalcState mixed = run('1+' * 500);
      expect(mixed.expression.length, lessThanOrEqualTo(maxExpressionLength));
    });
    test('после предела C снова разрешает ввод', () {
      final CalcState full = run('1' * 500);
      expect(run('C', from: full).expression.length, maxExpressionLength - 1);
      expect(run('C2', from: full).expression.endsWith('2'), isTrue);
    });
    test('ведущие нули', () {
      expect(run('000123').expression, '123');
      expect(run('0.0.0').expression, '0.00');
    });
    test('неизвестная кнопка ничего не меняет', () {
      const CalcState s = CalcState(expression: '5+', result: '7');
      expect(pressKey(s, 'x'), s);
      expect(pressKey(s, ''), s);
      expect(pressKey(s, '12'), s);
    });

    test('пустое выражение (не должно возникать) не роняет ввод', () {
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

  group('calculate и formatNumber', () {
    test('calculate не бросает исключений', () {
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
    test('calculate: пустое после очистки хвоста даёт 0', () {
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
    test('равенство по значению', () {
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
    test('toString читается', () {
      expect(
        const CalcState().toString(),
        'CalcState(expression: 0, result: 0)',
      );
    });
  });

  group('случайные нажатия (fuzz): инварианты всегда верны', () {
    // Одно и то же зерно: тест воспроизводим. 20 000 нажатий случайных кнопок.
    test('ни исключений, ни нарушения правил ввода', () {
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
        state = pressKey(state, key); // не должно бросать

        final String e = state.expression;
        final String why = 'после $i нажатий, последняя кнопка "$key": $state';

        expect(e, isNotEmpty, reason: why);
        expect(e.length, lessThanOrEqualTo(maxExpressionLength), reason: why);
        expect(RegExp(r'^[0-9+\-*/.]+$').hasMatch(e), isTrue, reason: why);
        // не больше одной точки в числе
        expect(RegExp(r'\.[0-9]*\.').hasMatch(e), isFalse, reason: why);
        // число не начинается с точки
        expect(RegExp(r'(^|[+\-*/])\.').hasMatch(e), isFalse, reason: why);
        // нет ведущих нулей вида 007
        expect(RegExp(r'(^|[+\-*/])0[0-9]').hasMatch(e), isFalse, reason: why);
        // после оператора нельзя + * / (только минус как знак числа)
        expect(RegExp(r'[+\-*/][+*/]').hasMatch(e), isFalse, reason: why);
        // не больше двух минусов подряд и не "--" в самом начале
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
