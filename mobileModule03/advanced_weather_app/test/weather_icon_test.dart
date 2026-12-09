// Iconos según los códigos de tiempo: cada código conocido debe tener su propio icono
// con sentido, y el desconocido un «signo de interrogación», no una caída.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/03-ex02.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:advanced_weather_app/models/weather_code.dart';
import 'package:advanced_weather_app/ui/weather_icon.dart';

void main() {
  // Todos los códigos que conoce describeWeatherCode (tabla WMO de Open-Meteo).
  const List<int> knownCodes = [
    0, 1, 2, 3, 45, 48, 51, 53, 55, 56, 57, 61, 63, 65, 66, 67,
    71, 73, 75, 77, 80, 81, 82, 85, 86, 95, 96, 97, 99,
  ];

  test('cada código conocido tiene icono, no el «signo de interrogación»', () {
    for (final int code in knownCodes) {
      expect(weatherIcon(code), isNot(Icons.help_outline), reason: 'código $code');
      expect(describeWeatherCode(code), isNot('Unknown weather'), reason: 'código $code');
    }
  });

  test('código desconocido: signo de interrogación', () {
    expect(weatherIcon(42), Icons.help_outline);
    expect(weatherIcon(-1), Icons.help_outline);
  });

  test('el día y la noche se distinguen solo en el cielo despejado', () {
    expect(weatherIcon(0), Icons.wb_sunny);
    expect(weatherIcon(0, isDay: false), Icons.nights_stay);
    expect(weatherIcon(1, isDay: false), Icons.nights_stay);
    expect(weatherIcon(61, isDay: false), weatherIcon(61));
    expect(weatherIcon(3, isDay: false), weatherIcon(3));
  });

  test('familias: lluvia, nieve, tormenta, niebla, llovizna', () {
    expect(weatherIcon(63), Icons.water_drop);
    expect(weatherIcon(81), Icons.water_drop);
    expect(weatherIcon(73), Icons.ac_unit);
    expect(weatherIcon(86), Icons.ac_unit);
    expect(weatherIcon(95), Icons.thunderstorm);
    expect(weatherIcon(45), Icons.foggy);
    expect(weatherIcon(53), Icons.grain);
  });

  test('colores: el sol amarillo, la luna pálida, lo demás claro', () {
    expect(weatherIconColor(0), const Color(0xFFFFC857));
    expect(weatherIconColor(0, isDay: false), const Color(0xFFCFD8FF));
    expect(weatherIconColor(61), const Color(0xFFE8F1FF));
  });
}
