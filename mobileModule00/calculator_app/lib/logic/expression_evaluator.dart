// Вычисление арифметического выражения из строки. Чистый Dart: без Flutter,
// поэтому проверяется обычными тестами, без экрана.
//
// Грамматика (приоритеты: * и / сильнее + и -, унарный минус сильнее всего):
//
//   выражение := слагаемое (('+' | '-') слагаемое)*
//   слагаемое := множитель (('*' | '/') множитель)*
//   множитель := '-'* число            (любое число минусов перед числом)
//   число     := цифры ['.' [цифры]]  |  '.' цифры
//
// Примеры: "1+2*3-5/2" = 4.5; "59-89+-20/6" = -33.333333333333336;
// "5--3" = 8 (минус перед числом это знак числа, а не вычитание).

/// Ошибка вычисления: плохое выражение, деление на ноль, переполнение.
/// Это обычное «ожидаемое» исключение: вызывающий код его ловит.
class CalcError implements Exception {
  const CalcError(this.message);

  final String message;

  @override
  String toString() => 'CalcError: $message';
}

/// Вычисляет выражение [source] и возвращает конечное число (не NaN и не
/// бесконечность). При любой проблеме бросает [CalcError], других исключений
/// не бросает.
double evaluate(String source) {
  final _Parser parser = _Parser(source);
  final double value = parser.parseExpression();
  parser.expectEnd();
  return value;
}

bool _isDigit(String ch) {
  final int code = ch.codeUnitAt(0);
  return code >= 48 && code <= 57; // '0'..'9'
}

/// Любой результат операции обязан быть конечным числом, иначе это ошибка.
/// Ловит и бесконечность (переполнение), и NaN.
double _checked(double value) {
  if (value.isNaN || value.isInfinite) {
    throw const CalcError('результат не является конечным числом');
  }
  return value;
}

class _Parser {
  _Parser(this._text);

  final String _text;
  int _pos = 0; // индекс следующего необработанного символа

  bool get _atEnd => _pos >= _text.length;
  String get _peek => _text[_pos]; // вызывать только при !_atEnd

  void expectEnd() {
    if (!_atEnd) {
      throw CalcError('лишний символ "$_peek" на позиции $_pos');
    }
  }

  // выражение := слагаемое (('+' | '-') слагаемое)*
  double parseExpression() {
    double value = _parseTerm();
    while (!_atEnd && (_peek == '+' || _peek == '-')) {
      final String op = _text[_pos++];
      final double right = _parseTerm();
      value = _checked(op == '+' ? value + right : value - right);
    }
    return value;
  }

  // слагаемое := множитель (('*' | '/') множитель)*
  double _parseTerm() {
    double value = _parseFactor();
    while (!_atEnd && (_peek == '*' || _peek == '/')) {
      final String op = _text[_pos++];
      final double right = _parseFactor();
      if (op == '/' && right == 0) {
        throw const CalcError('деление на ноль');
      }
      value = _checked(op == '*' ? value * right : value / right);
    }
    return value;
  }

  // множитель := '-'* число
  // Минусы считаем циклом, а не рекурсией: сто тысяч минусов подряд не
  // переполнят стек вызовов.
  double _parseFactor() {
    bool negative = false;
    while (!_atEnd && _peek == '-') {
      negative = !negative;
      _pos++;
    }
    final double number = _parseNumber();
    return negative ? -number : number;
  }

  // число := цифры ['.' [цифры]] | '.' цифры
  double _parseNumber() {
    final int start = _pos;
    int digits = 0;
    int dots = 0;
    while (!_atEnd) {
      final String ch = _peek;
      if (_isDigit(ch)) {
        digits++;
      } else if (ch == '.') {
        dots++;
      } else {
        break;
      }
      _pos++;
    }
    if (digits == 0 || dots > 1) {
      throw CalcError('некорректное число на позиции $start');
    }
    String text = _text.substring(start, _pos);
    // Приводим к виду, который точно понимает double.parse: "5." -> "5.0", ".5" -> "0.5".
    if (text.startsWith('.')) text = '0$text';
    if (text.endsWith('.')) text = '${text}0';
    // Очень длинная строка цифр даёт бесконечность: _checked превратит это в ошибку.
    return _checked(double.parse(text));
  }
}
