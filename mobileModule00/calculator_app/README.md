# calculator_app

Calculadora (Piscine Mobile, módulo 00, ejercicio ex03 «It's Alive!»). Es la interfaz de
[ex02](../ex02) con lógica viva: cuatro operaciones, prioridades (`1+2*3-5/2 = 4.5`), números
negativos y decimales, `C` (borrar el último carácter), `AC` (borrarlo todo). **La aplicación no se
cae**: la división por cero, una expresión cortada o números enormes dan `Error` en el campo del
resultado, y no un fallo.

## Cómo está organizado

    lib/
      main.dart                      interfaz (casi como en ex02) + un único manejador de pulsaciones
      logic/                         Dart puro, sin Flutter: se prueba sin pantalla
        expression_evaluator.dart      cadena "1+2*3-5/2" -> número (análisis propio, prioridades)
        calculator_input.dart          qué hace CADA botón con la expresión (reglas de entrada)
    test/
      expression_evaluator_test.dart   evaluador: ejemplos, errores, números enormes
      calculator_input_test.dart       reglas de entrada + 20 000 pulsaciones aleatorias (invariantes)
      widget_test.dart                 pantalla: composición, salida por consola, escenarios, tamaños de pantalla

No hay paquetes externos (el enunciado permite `math_expressions` «o similar», pero calculamos nosotros).

## Primera ejecución

    cd ~/Projects/Mobile/mobileModule00/calculator_app
    flutter create --platforms=android,web --project-name calculator_app .
    flutter pub get
    flutter analyze
    flutter test
    flutter run -d <dispositivo>

`flutter create .` en una carpeta no vacía solo completa lo que falta (`android/`, `web/`, `.metadata`)
y no toca el código ni `pubspec.yaml`. El proyecto de esta carpeta **no se ha ejecutado nunca** (en el
entorno de preparación no había Flutter): la lógica se contrastó con una copia en Python, y el resto
lo comprobará el primer `flutter test`.

El espacio en disco se acaba rápido (una compilación de Android ocupa cerca de 1 GB por proyecto):
tras trabajar, ejecuta `tools/clean_builds.sh` desde la raíz del repositorio.
