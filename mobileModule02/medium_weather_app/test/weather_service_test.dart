// Tests del análisis del pronóstico de Open-Meteo. La respuesta se montó a mano según la documentación
// (https://open-meteo.com/en/docs); tiene la misma forma que la real.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/02-ex02.md).

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medium_weather_app/failures.dart';
import 'package:medium_weather_app/models/weather_report.dart';
import 'package:medium_weather_app/services/weather_service.dart';

import 'fakes.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

String two(int v) => v.toString().padLeft(2, '0');

// Pronóstico de 2 días por horas (48 valores) y 7 días por días.
// «Ahora» es el 28 de noviembre, 14:15. Parte de los números son enteros: en las respuestas reales pasa.
Map<String, dynamic> forecastJson() {
  final List<String> hourTimes = [
    for (final int day in [28, 29])
      for (int h = 0; h < 24; h++) '2026-11-$day' 'T${two(h)}:00',
  ];
  return {
    'latitude': 41.4,
    'longitude': 2.2,
    'timezone': 'Europe/Madrid',
    'current': {
      'time': '2026-11-28T14:15',
      'interval': 900,
      'temperature_2m': 12.3,
      'weather_code': 2,
      'wind_speed_10m': 10, // ¡número entero!
    },
    'hourly': {
      'time': hourTimes,
      'temperature_2m': List.generate(48, (int i) => i), // enteros
      'weather_code': List.filled(48, 3),
      'wind_speed_10m': List.generate(48, (int i) => i * 0.5),
    },
    'daily': {
      'time': [for (int d = 28; d <= 30; d++) '2026-11-$d', '2026-12-01', '2026-12-02', '2026-12-03', '2026-12-04'],
      'weather_code': [0, 1, 2, 3, 61, 63, 95],
      'temperature_2m_max': [14.0, 13.5, 12.0, 11.0, 10.0, 9.0, 8.5],
      'temperature_2m_min': [6.0, 5.5, 5.0, 4.0, 3.0, 2.0, 1.5],
    },
  };
}

void main() {
  test('analiza el ahora, el hoy por horas y la semana por días', () async {
    final service = OpenMeteoWeatherService(
      MockClient((_) async => jsonResponse(forecastJson())),
    );

    final WeatherReport report = await service.fetch(barcelona);

    // ahora
    expect(report.place, barcelona);
    expect(report.current.temperature, 12.3);
    expect(report.current.windSpeed, 10.0); // 10 (int) pasó a ser 10.0
    expect(report.current.description, 'Partly cloudy');

    // por horas: de los 48 valores queda exactamente «hoy» (24)
    expect(report.hourly, hasLength(24));
    expect(report.hourly.first.time, DateTime(2026, 11, 28, 0));
    expect(report.hourly.last.time, DateTime(2026, 11, 28, 23));
    expect(report.hourly[5].temperature, 5.0);
    expect(report.hourly[5].windSpeed, 2.5);
    expect(report.hourly[5].description, 'Overcast');

    // por días
    expect(report.daily, hasLength(7));
    expect(report.daily.first.date, DateTime(2026, 11, 28));
    expect(report.daily.first.maxTemperature, 14.0);
    expect(report.daily.first.minTemperature, 6.0);
    expect(report.daily.first.description, 'Clear sky');
    expect(report.daily.last.description, 'Thunderstorm');
  });

  test('construye la petición correcta: coordenadas, variables, unidades, zona horaria', () async {
    late Uri url;
    final service = OpenMeteoWeatherService(
      MockClient((http.Request request) async {
        url = request.url;
        return jsonResponse(forecastJson());
      }),
    );

    await service.fetch(barcelona);

    final Map<String, String> q = url.queryParameters;
    expect(url.host, 'api.open-meteo.com');
    expect(url.path, '/v1/forecast');
    expect(q['latitude'], '41.38879');
    expect(q['longitude'], '2.15899');
    expect(q['current'], 'temperature_2m,weather_code,wind_speed_10m');
    expect(q['hourly'], 'temperature_2m,weather_code,wind_speed_10m');
    expect(q['daily'], 'weather_code,temperature_2m_max,temperature_2m_min');
    expect(q['timezone'], 'auto');
    expect(q['temperature_unit'], 'celsius');
    expect(q['wind_speed_unit'], 'kmh');
  });

  test('sin el bloque current: ServerFailure', () async {
    final json = forecastJson()..remove('current');
    final service = OpenMeteoWeatherService(
      MockClient((_) async => jsonResponse(json)),
    );

    await expectLater(service.fetch(barcelona), throwsA(isA<ServerFailure>()));
  });

  test('null en lugar de la temperatura: ServerFailure', () async {
    final json = forecastJson();
    // Copia con tipo amplio: el literal original es Map<String, Object> y no admite nulls dentro.
    final Map<String, dynamic> hourly = Map<String, dynamic>.from(json['hourly'] as Map);
    hourly['temperature_2m'] = List<Object?>.filled(48, null);
    json['hourly'] = hourly;
    final service = OpenMeteoWeatherService(
      MockClient((_) async => jsonResponse(json)),
    );

    await expectLater(service.fetch(barcelona), throwsA(isA<ServerFailure>()));
  });

  test('400 con motivo: ServerFailure', () async {
    final service = OpenMeteoWeatherService(
      MockClient(
        (_) async => jsonResponse({'error': true, 'reason': 'Invalid variable'}, 400),
      ),
    );

    await expectLater(
      service.fetch(barcelona),
      throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'código', 400)),
    );
  });

  test('sin red: ConnectionFailure', () async {
    final service = OpenMeteoWeatherService(
      MockClient((_) async => throw http.ClientException('offline')),
    );

    await expectLater(service.fetch(barcelona), throwsA(isA<ConnectionFailure>()));
  });
}
