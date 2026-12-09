// Funciones pequeñas y puras: códigos de tiempo y formato.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/02-ex02.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:medium_weather_app/models/coordinates.dart';
import 'package:medium_weather_app/models/place.dart';
import 'package:medium_weather_app/models/weather_code.dart';
import 'package:medium_weather_app/ui/formatters.dart';

void main() {
  group('describeWeatherCode', () {
    test('códigos conocidos', () {
      expect(describeWeatherCode(0), 'Clear sky');
      expect(describeWeatherCode(3), 'Overcast');
      expect(describeWeatherCode(61), 'Slight rain');
      expect(describeWeatherCode(95), 'Thunderstorm');
      expect(describeWeatherCode(99), 'Thunderstorm with heavy hail');
    });

    test('un código desconocido no tumba el programa', () {
      expect(describeWeatherCode(42), 'Unknown weather');
      expect(describeWeatherCode(-1), 'Unknown weather');
    });
  });

  group('formato', () {
    test('temperatura: un decimal, sin «-0.0»', () {
      expect(formatTemperature(12.34), '12.3°C');
      expect(formatTemperature(-5), '-5.0°C');
      expect(formatTemperature(-0.04), '0.0°C');
    });

    test('viento', () {
      expect(formatWind(10), '10.0 km/h');
      expect(formatWind(3.26), '3.3 km/h');
    });

    test('hora y fecha con ceros a la izquierda', () {
      expect(formatHour(DateTime(2026, 11, 28, 7, 5)), '07:05');
      expect(formatDate(DateTime(2026, 3, 4)), '2026-03-04');
    });
  });

  group('Place', () {
    test('subtitle: región y país, saltando los que faltan', () {
      const c = Coordinates(0, 0);
      expect(const Place(name: 'A', coordinates: c, region: 'R', country: 'C').subtitle, 'R, C');
      expect(const Place(name: 'A', coordinates: c, country: 'C').subtitle, 'C');
      expect(const Place(name: 'A', coordinates: c).subtitle, isEmpty);
    });

    test('atCoordinates: el nombre son las propias coordenadas', () {
      expect(Place.atCoordinates(const Coordinates(41.3874, 2.1686)).name, '41.3874, 2.1686');
    });
  });
}
