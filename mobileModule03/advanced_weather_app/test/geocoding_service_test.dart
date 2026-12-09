// Tests de la búsqueda de ciudades (Open-Meteo Geocoding) con un cliente HTTP simulado.
// No hay red: MockClient recibe la petición y devuelve una respuesta preparada de antemano.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/02-ex01.md).

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:advanced_weather_app/failures.dart';
import 'package:advanced_weather_app/models/place.dart';
import 'package:advanced_weather_app/services/geocoding_service.dart';

// Respuesta en UTF-8 con la cabecera correcta, como la de un servidor real.
http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  test('analiza la lista de lugares: nombre, región, país, coordenadas', () async {
    final service = OpenMeteoGeocodingService(
      MockClient(
        (_) async => jsonResponse({
          'results': [
            {
              'id': 2988507,
              'name': 'Paris',
              'latitude': 48.85341,
              'longitude': 2.3488,
              'country': 'France',
              'admin1': 'Île-de-France',
            },
            {
              // sin admin1, y las coordenadas son números enteros
              'id': 4717560,
              'name': 'Paris',
              'latitude': 33,
              'longitude': -95,
              'country': 'United States',
            },
          ],
        }),
      ),
    );

    final List<Place> places = await service.search('Paris');

    expect(places, hasLength(2));
    expect(places[0].name, 'Paris');
    expect(places[0].region, 'Île-de-France'); // UTF-8 no se estropea
    expect(places[0].country, 'France');
    expect(places[0].coordinates.latitude, 48.85341);
    expect(places[1].region, isNull);
    expect(places[1].subtitle, 'United States');
    expect(places[1].coordinates.latitude, 33.0);
  });

  test('construye la petición correcta y escapa el nombre', () async {
    late Uri url;
    final service = OpenMeteoGeocodingService(
      MockClient((http.Request request) async {
        url = request.url;
        return jsonResponse({});
      }),
    );

    await service.search('São Paulo, Brazil', count: 3);

    expect(url.host, 'geocoding-api.open-meteo.com');
    expect(url.path, '/v1/search');
    expect(url.queryParameters['name'], 'São Paulo, Brazil');
    expect(url.queryParameters['count'], '3');
    expect(url.queryParameters['language'], 'en');
  });

  test('sin la clave results: lista vacía', () async {
    final service = OpenMeteoGeocodingService(
      MockClient((_) async => jsonResponse({'generationtime_ms': 0.5})),
    );

    expect(await service.search('Atlantis'), isEmpty);
  });

  test('400 (nombre no válido): también «no se encontró nada»', () async {
    final service = OpenMeteoGeocodingService(
      MockClient(
        (_) async => jsonResponse({'error': true, 'reason': 'bad name'}, 400),
      ),
    );

    expect(await service.search('x' * 500), isEmpty);
  });

  test('500: ServerFailure con código', () async {
    final service = OpenMeteoGeocodingService(
      MockClient((_) async => jsonResponse({}, 500)),
    );

    await expectLater(
      service.search('Paris'),
      throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'código', 500)),
    );
  });

  test('sin red (ClientException): ConnectionFailure', () async {
    final service = OpenMeteoGeocodingService(
      MockClient((_) async => throw http.ClientException('no network')),
    );

    await expectLater(
      service.search('Paris'),
      throwsA(isA<ConnectionFailure>()),
    );
  });

  test('tiempo de espera agotado: ConnectionFailure', () async {
    final service = OpenMeteoGeocodingService(
      MockClient((_) async => throw TimeoutException('too slow')),
    );

    await expectLater(
      service.search('Paris'),
      throwsA(isA<ConnectionFailure>()),
    );
  });

  test('no es JSON: ServerFailure', () async {
    final service = OpenMeteoGeocodingService(
      MockClient((_) async => http.Response('<html>oops</html>', 200)),
    );

    await expectLater(service.search('Paris'), throwsA(isA<ServerFailure>()));
  });

  test('JSON con forma distinta: ServerFailure', () async {
    final service = OpenMeteoGeocodingService(
      MockClient(
        (_) async => jsonResponse({
          'results': [
            {'name': 42, 'latitude': 'north', 'longitude': 2},
          ],
        }),
      ),
    );

    await expectLater(service.search('Paris'), throwsA(isA<ServerFailure>()));
  });
}
