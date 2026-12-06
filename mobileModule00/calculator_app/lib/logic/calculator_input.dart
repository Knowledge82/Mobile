// Правила ввода калькулятора: что происходит с выражением и результатом при
// нажатии каждой кнопки. Чистый Dart (без Flutter): вход «состояние + кнопка»,
// выход «новое состояние». Благодаря этому всю логику можно проверять тестами
// без экрана, а интерфейс остаётся тонкой оболочкой.
//
// Два уровня защиты от падений:
//   1) ввод не пускает мусор (две точки в числе, «5*/», ведущие нули и т. д.);
//   2) вычисление всё равно защищено: любая ошибка превращается в 'Error'.

import 'expression_evaluator.dart';

/// Текст в поле результата, когда посчитать нельзя.
const String errorText = 'Error';

/// Предел длины выражения. Нужен, чтобы выражение не росло бесконечно
/// (поле на экране маленькое, а парсеру незачем получать мегабайты).
const int maxExpressionLength = 50;

const String _zero = '0';
const Set<String> _operators = {'+', '-', '*', '/'};

/// Что показывают два поля калькулятора.
class CalcState {
  const CalcState({this.expression = _zero, this.result = _zero});

  final String expression;
  final String result;

  @override
  bool operator ==(Object other) =>
      other is CalcState &&
      other.expression == expression &&
      other.result == result;

  @override
  int get hashCode => Object.hash(expression, result);

  @override
  String toString() => 'CalcState(expression: $expression, result: $result)';
}

/// Главная функция: применяет нажатие кнопки [key] к состоянию [state].
/// Неизвестная кнопка не меняет ничего. Никогда не бросает исключений.
CalcState pressKey(CalcState state, String key) {
  switch (key) {
    case 'AC':
      return const CalcState();
    case 'C':
      return _deleteLast(state);
    case '=':
      return CalcState(
        expression: state.expression,
        result: calculate(state.expression),
      );
    case '.':
      return _dot(state);
    case '+':
    case '-':
    case '*':
    case '/':
      return _operator(state, key);
    default:
      if (key.length == 1 && _isDigitChar(key)) return _digit(state, key);
      return state;
  }
}

/// Считает выражение и возвращает текст для поля результата. Никогда не
/// бросает исключений: любая проблема даёт 'Error'.
String calculate(String expression) {
  try {
    // Оборванное выражение ("5+", "5*-") считаем без хвостовых операторов.
    String text = expression;
    while (text.isNotEmpty && _operators.contains(text[text.length - 1])) {
      text = text.substring(0, text.length - 1);
    }
    if (text.isEmpty) return _zero;
    return formatNumber(evaluate(text));
  } on CalcError {
    return errorText;
  } catch (_) {
    // Страховка «приложение никогда не падает»: даже непредвиденная ошибка
    // не должна дойти до пользователя как краш.
    return errorText;
  }
}

/// Красивая запись числа: целые без ".0", дроби полным `double` (как на
/// картинке сабжа: -33.333333333333336).
String formatNumber(double value) {
  if (value == value.truncateToDouble() && value.abs() < 1e15) {
    return value.toInt().toString(); // 6.0 -> "6", -0.0 -> "0"
  }
  final String text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

// ---------------------------------------------------------------------------
// Ввод
// ---------------------------------------------------------------------------

bool _isDigitChar(String ch) {
  final int code = ch.codeUnitAt(0);
  return code >= 48 && code <= 57;
}

CalcState _withExpression(CalcState state, String expression) =>
    CalcState(expression: expression, result: state.result);

/// Хвост выражения из цифр и точек: текущее вводимое число ("" если выражение
/// заканчивается оператором).
String _trailingNumber(String expression) {
  int i = expression.length;
  while (i > 0 &&
      (_isDigitChar(expression[i - 1]) || expression[i - 1] == '.')) {
    i--;
  }
  return expression.substring(i);
}

// Цифра. "0" в начале это заглушка: первая цифра заменяет её. Ведущие нули
// в числе ("000123", "5+007") не копятся: единственный "0" заменяется цифрой.
CalcState _digit(CalcState state, String digit) {
  final String e = state.expression;
  if (e == _zero) return _withExpression(state, digit);
  if (e.length >= maxExpressionLength) return state;
  if (_trailingNumber(e) == _zero) {
    return _withExpression(state, e.substring(0, e.length - 1) + digit);
  }
  return _withExpression(state, e + digit);
}

// Точка. Одна на число; после оператора вставляем "0." ("5+" -> "5+0.").
CalcState _dot(CalcState state) {
  final String e = state.expression;
  final String number = _trailingNumber(e);
  if (number.contains('.')) return state;
  if (number.isEmpty) {
    if (e.length + 2 > maxExpressionLength) return state;
    return _withExpression(state, '${e}0.');
  }
  if (e.length >= maxExpressionLength) return state;
  return _withExpression(state, '$e.');
}

// Оператор. Разрешены: бинарный оператор после числа; "-" как знак числа в
// начале и после оператора ("-5", "5*-3", "5--3"); замена оператора на другой.
CalcState _operator(CalcState state, String op) {
  final String e = state.expression;

  if (e == _zero) {
    // Заглушка "0": минус начинает отрицательное число, остальные
    // операторы работают с нулём ("0+").
    return _withExpression(state, op == '-' ? '-' : '0$op');
  }

  final String last = e[e.length - 1];
  if (!_operators.contains(last)) {
    // Выражение заканчивается числом: дописываем оператор.
    if (e.length >= maxExpressionLength) return state;
    return _withExpression(state, e + op);
  }

  // Выражение заканчивается оператором. Минус, стоящий в начале или сразу
  // после другого оператора, это знак числа: после него допустима только цифра.
  final bool lastIsSign =
      last == '-' && (e.length == 1 || _operators.contains(e[e.length - 2]));
  if (lastIsSign) return state;

  // Последний символ это бинарный оператор.
  if (op == '-') {
    // "5*" + "-" -> "5*-" (отрицательное число), "5-" + "-" -> "5--".
    if (e.length >= maxExpressionLength) return state;
    return _withExpression(state, '$e-');
  }
  // Любой другой оператор заменяет предыдущий: "5+" + "*" -> "5*".
  return _withExpression(state, e.substring(0, e.length - 1) + op);
}

// C: удалить последний символ; пустое выражение превращается в "0".
CalcState _deleteLast(CalcState state) {
  final String e = state.expression;
  if (e.length <= 1) return _withExpression(state, _zero);
  return _withExpression(state, e.substring(0, e.length - 1));
}
