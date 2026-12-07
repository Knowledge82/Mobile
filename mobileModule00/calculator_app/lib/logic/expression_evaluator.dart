// puro Dart aqui sin Flutter.
// hacemos calculos de una String.

// Ejemplos:
// "1+2*3-5/2" = 4.5;
// "59-89+-20/6" = -33.333333333333336;
// "5--3" = 8

/// Error de evaluación: expresión incorrecta, división por cero, desbordamiento.
class CalcError implements Exception {
  const CalcError(this.message);

  final String message;

  @override
  String toString() => 'CalcError: $message';
}

/// Calcula [source] y devuelve numero (ni NaN ni inf)
/// Tira [CalcError] si falla
double evaluate(String source) {
  final _Parser parser = _Parser(source);
  final double value = parser.parseExpression();
  parser.expectEnd();
  return value;
}

bool _isDigit(String ch) {
  final int code = ch.codeUnitAt(
    0,
  ); // no hay char en Dart, siempre es una String
  return code >= 48 && code <= 57; // '0'..'9'
}

/// Comprobamos NaN y Inf
double _checked(double value) {
  if (value.isNaN || value.isInfinite) {
    throw const CalcError('El resultado no es un número finito.');
  }
  return value;
}

class _Parser {
  _Parser(this._text);

  final String _text;
  int _pos = 0; // index del siguiente no parseado

  bool get _atEnd => _pos >= _text.length;
  String get _peek => _text[_pos];

  void expectEnd() {
    if (!_atEnd) {
      throw CalcError('caracter adicional "$_peek" en la posicion $_pos');
    }
  }

  // expresión := término (('+' | '-') término)*
  double parseExpression() {
    double value = _parseTerm();
    while (!_atEnd && (_peek == '+' || _peek == '-')) {
      final String op = _text[_pos++];
      final double right = _parseTerm();
      value = _checked(op == '+' ? value + right : value - right);
    }
    return value;
  }

  // término := factor (('*' | '/') factor)*
  double _parseTerm() {
    double value = _parseFactor();
    while (!_atEnd && (_peek == '*' || _peek == '/')) {
      final String op = _text[_pos++];
      final double right = _parseFactor();
      if (op == '/' && right == 0) {
        throw const CalcError('división por cero');
      }
      value = _checked(op == '*' ? value * right : value / right);
    }
    return value;
  }

  // factor := '-'* número
  // Los menos se cuentan con un bucle, no con recursión: cien mil menos
  // seguidos no desbordan la pila de llamadas.
  double _parseFactor() {
    bool negative = false;
    while (!_atEnd && _peek == '-') {
      negative = !negative;
      _pos++;
    }
    final double number = _parseNumber();
    return negative ? -number : number;
  }

  // número := dígitos ['.' [dígitos]] | '.' dígitos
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
      throw CalcError('número incorrecto en la posición $start');
    }
    String text = _text.substring(start, _pos);
    // Convierte a un formato que double.parse entienda exactamente: "5." -> "5.0", ".5" -> "0.5".
    if (text.startsWith('.')) text = '0$text';
    if (text.endsWith('.')) text = '${text}0';

    // Una cadena de números muy larga produce infinito: _checked lo convertirá en un error.
    return _checked(double.parse(text));
  }
}
