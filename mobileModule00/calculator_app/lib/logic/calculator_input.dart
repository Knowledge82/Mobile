// Reglas de entrada de la calculadora: qué ocurre con la expresión y con el
// resultado al pulsar cada botón. Dart puro (sin Flutter): entrada «estado +
// botón», salida «estado nuevo». Así toda la lógica se puede probar con tests
// sin pantalla, y la interfaz queda como una capa fina.
//
// Dos niveles de protección contra caídas:
//   1) la entrada no deja pasar basura (dos puntos en un número, «5*/»,
//      ceros a la izquierda, etc.);
//   2) el cálculo también está protegido: cualquier error se convierte en
//      'Error'.

import 'expression_evaluator.dart';

/// Texto del campo de resultado cuando no se puede calcular.
const String errorText = 'Error';

/// Límite de longitud de la expresión. Hace falta para que la expresión no
/// crezca sin fin (el campo en pantalla es pequeño y el analizador no tiene
/// por qué recibir megabytes).
const int maxExpressionLength = 50;

const String _zero = '0';
const Set<String> _operators = {'+', '-', '*', '/'};

/// Lo que muestran los dos campos de la calculadora.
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

/// Función principal: aplica la pulsación del botón [key] al estado [state].
/// Un botón desconocido no cambia nada. Nunca lanza excepciones.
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

/// Calcula la expresión y devuelve el texto para el campo de resultado. Nunca
/// lanza excepciones: cualquier problema da 'Error'.
String calculate(String expression) {
  try {
    // Una expresión cortada ("5+", "5*-") se calcula sin los operadores finales.
    String text = expression;
    while (text.isNotEmpty && _operators.contains(text[text.length - 1])) {
      text = text.substring(0, text.length - 1);
    }
    if (text.isEmpty) return _zero;
    return formatNumber(evaluate(text));
  } on CalcError {
    return errorText;
  } catch (_) {
    // Red de seguridad «la aplicación nunca se cae»: ni siquiera un error
    // imprevisto debe llegar al usuario como un fallo.
    return errorText;
  }
}

/// Escritura bonita del número: los enteros sin ".0", las fracciones con el
/// `double` completo (como en la imagen del sujeto: -33.333333333333336).
String formatNumber(double value) {
  if (value == value.truncateToDouble() && value.abs() < 1e15) {
    return value.toInt().toString(); // 6.0 -> "6", -0.0 -> "0"
  }
  final String text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

// ---------------------------------------------------------------------------
// Entrada
// ---------------------------------------------------------------------------

bool _isDigitChar(String ch) {
  final int code = ch.codeUnitAt(0);
  return code >= 48 && code <= 57;
}

CalcState _withExpression(CalcState state, String expression) =>
    CalcState(expression: expression, result: state.result);

/// Cola de la expresión formada por dígitos y puntos: el número que se está
/// escribiendo ("" si la expresión termina en un operador).
String _trailingNumber(String expression) {
  int i = expression.length;
  while (i > 0 &&
      (_isDigitChar(expression[i - 1]) || expression[i - 1] == '.')) {
    i--;
  }
  return expression.substring(i);
}

// Dígito. El "0" del principio es un marcador de posición: el primer dígito lo
// sustituye. Los ceros a la izquierda de un número ("000123", "5+007") no se
// acumulan: un único "0" se sustituye por el dígito.
CalcState _digit(CalcState state, String digit) {
  final String e = state.expression;
  if (e == _zero) return _withExpression(state, digit);
  if (e.length >= maxExpressionLength) return state;
  if (_trailingNumber(e) == _zero) {
    return _withExpression(state, e.substring(0, e.length - 1) + digit);
  }
  return _withExpression(state, e + digit);
}

// Punto. Solo uno por número; después de un operador insertamos "0."
// ("5+" -> "5+0.").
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

// Operador. Permitidos: un operador binario después de un número; "-" como
// signo del número al principio y después de un operador ("-5", "5*-3",
// "5--3"); y sustituir un operador por otro.
CalcState _operator(CalcState state, String op) {
  final String e = state.expression;

  // La expresión vacía no debería existir, pero la tratamos como "0" por
  // seguridad: así `e[e.length - 1]` de abajo nunca falla.
  if (e.isEmpty || e == _zero) {
    // Marcador "0": el menos empieza un número negativo, los demás operadores
    // trabajan con el cero ("0+").
    return _withExpression(state, op == '-' ? '-' : '0$op');
  }

  final String last = e[e.length - 1];
  if (!_operators.contains(last)) {
    // La expresión termina en un número: añadimos el operador.
    if (e.length >= maxExpressionLength) return state;
    return _withExpression(state, e + op);
  }

  // La expresión termina en un operador. Un menos que está al principio o justo
  // después de otro operador es el signo de un número: después solo se admite
  // un dígito.
  final bool lastIsSign =
      last == '-' && (e.length == 1 || _operators.contains(e[e.length - 2]));
  if (lastIsSign) return state;

  // El último carácter es un operador binario.
  if (op == '-') {
    // "5*" + "-" -> "5*-" (número negativo), "5-" + "-" -> "5--".
    if (e.length >= maxExpressionLength) return state;
    return _withExpression(state, '$e-');
  }
  // Cualquier otro operador sustituye al anterior: "5+" + "*" -> "5*".
  return _withExpression(state, e.substring(0, e.length - 1) + op);
}

// C: borrar el último carácter; una expresión vacía se convierte en "0".
CalcState _deleteLast(CalcState state) {
  final String e = state.expression;
  if (e.length <= 1) return _withExpression(state, _zero);
  return _withExpression(state, e.substring(0, e.length - 1));
}
