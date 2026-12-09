// Tests del controlador con dobles: toda la lógica de la app sin red, GPS ni pantalla.
// Los temporizadores aquí son reales pero cortos (milisegundos): debounce y reintento.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/02-ex00.md ... docs/02-ex03.md; la lógica viene heredada del módulo 02).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_weather_app/failures.dart';
import 'package:advanced_weather_app/models/place.dart';
import 'package:advanced_weather_app/models/weather_report.dart';
import 'package:advanced_weather_app/services/weather_service.dart';
import 'package:advanced_weather_app/state/weather_controller.dart';
import 'package:advanced_weather_app/state/weather_state.dart';

import 'fakes.dart';

Future<void> pause([int milliseconds = 60]) =>
    Future<void>.delayed(Duration(milliseconds: milliseconds));

// Crea un conjunto de dobles y garantiza el dispose del controlador al final del test.
Rig makeRig({int debounceMs = 10, int retryMs = 30}) {
  final Rig rig = Rig(
    debounce: Duration(milliseconds: debounceMs),
    retry: Duration(milliseconds: retryMs),
  );
  addTearDown(rig.controller.dispose);
  return rig;
}

// Doble que responde solo cuando el test lo permite (para comprobar las condiciones de carrera).
class ManualWeatherService implements WeatherService {
  final Map<String, Completer<WeatherReport>> pending = {};

  @override
  Future<WeatherReport> fetch(Place place) {
    final Completer<WeatherReport> completer = Completer();
    pending[place.name] = completer;
    return completer.future;
  }
}

void main() {
  group('ex00: geolocalización', () {
    test('al principio no hay estado', () {
      final Rig rig = makeRig();
      expect(rig.controller.state, isA<WeatherIdle>());
    });

    test('GPS permitido: Loading y luego Loaded con el nombre del lugar', () async {
      final Rig rig = makeRig();
      final List<Type> seen = [];
      rig.controller.addListener(() => seen.add(rig.controller.state.runtimeType));

      await rig.controller.useCurrentLocation();

      expect(seen, [WeatherLoading, WeatherLoaded]);
      final WeatherLoaded loaded = rig.controller.state as WeatherLoaded;
      expect(loaded.report.place, barcelona); // nombre que viene del geocodificador inverso
      expect(rig.weather.requested.single, barcelona);
    });

    test('permiso denegado: error comprensible, la app sigue viva', () async {
      final Rig rig = makeRig();
      rig.location.result = const LocationDeniedFailure();

      await rig.controller.useCurrentLocation();

      final WeatherFailed failed = rig.controller.state as WeatherFailed;
      expect(failed.failure, isA<LocationDeniedFailure>());
      expect(failed.failure.message, contains('No access to your location'));
      expect(rig.weather.requested, isEmpty);
    });

    test('tras la denegación la búsqueda por ciudad funciona', () async {
      final Rig rig = makeRig();
      rig.location.result = const LocationDeniedFailure();
      await rig.controller.useCurrentLocation();

      await rig.controller.search('Paris');

      final WeatherLoaded loaded = rig.controller.state as WeatherLoaded;
      expect(loaded.report.place, paris);
    });

    test('cualquier error de geolocalización se convierte en estado, no en caída', () async {
      for (final WeatherFailure failure in const [
        LocationDeniedFailure(),
        LocationDeniedForeverFailure(),
        LocationServiceDisabledFailure(),
        LocationUnavailableFailure(),
      ]) {
        final Rig rig = makeRig();
        rig.location.result = failure;

        await rig.controller.useCurrentLocation();

        expect((rig.controller.state as WeatherFailed).failure, same(failure));
      }
    });
  });

  group('ex01: búsqueda y sugerencias', () {
    test('el geocodificador inverso no respondió: coordenadas en vez de nombre', () async {
      final Rig rig = makeRig();
      rig.reverse.result = const ServerFailure();

      await rig.controller.useCurrentLocation();

      final WeatherLoaded loaded = rig.controller.state as WeatherLoaded;
      expect(loaded.report.place.name, deviceCoordinates.toString());
    });

    test('search toma la primera ciudad encontrada (count = 1)', () async {
      final Rig rig = makeRig();

      await rig.controller.search('Par');

      expect((rig.controller.state as WeatherLoaded).report.place, paris);
    });

    test('search recorta los espacios', () async {
      final Rig rig = makeRig();

      await rig.controller.search('  Paris \n');

      expect(rig.geocoding.queries, ['Paris']);
    });

    test('una búsqueda vacía se ignora', () async {
      final Rig rig = makeRig();

      await rig.controller.search('   ');

      expect(rig.controller.state, isA<WeatherIdle>());
      expect(rig.geocoding.queries, isEmpty);
    });

    test('select carga el tiempo del lugar elegido sin buscar', () async {
      final Rig rig = makeRig();

      await rig.controller.select(parma);

      expect(rig.geocoding.queries, isEmpty);
      expect((rig.controller.state as WeatherLoaded).report.place, parma);
    });

    test('las sugerencias aparecen tras una pausa al escribir', () async {
      final Rig rig = makeRig();

      rig.controller.queryChanged('Par');
      expect(rig.controller.suggestions, isEmpty); // todavía no dio tiempo
      await pause();

      expect(rig.controller.suggestions, [paris, parma]);
    });

    test('escribir rápido da UNA sola petición (debounce)', () async {
      final Rig rig = makeRig(debounceMs: 30);

      rig.controller.queryChanged('Pa');
      rig.controller.queryChanged('Par');
      rig.controller.queryChanged('Pari');
      await pause(100);

      expect(rig.geocoding.queries, ['Pari']);
      expect(rig.controller.suggestions, [paris]);
    });

    test('con un carácter no buscamos', () async {
      final Rig rig = makeRig();

      rig.controller.queryChanged('P');
      await pause();

      expect(rig.geocoding.queries, isEmpty);
    });

    test('se borró el texto: las sugerencias desaparecen', () async {
      final Rig rig = makeRig();
      rig.controller.queryChanged('Par');
      await pause();
      expect(rig.controller.suggestions, isNotEmpty);

      rig.controller.queryChanged('');

      expect(rig.controller.suggestions, isEmpty);
    });

    test('elegir y buscar quitan las sugerencias y cancelan la petición pendiente', () async {
      final Rig rig = makeRig(debounceMs: 40);
      rig.controller.queryChanged('Par');

      await rig.controller.select(paris); // antes de que venza el debounce
      await pause(100);

      expect(rig.geocoding.queries, isEmpty);
      expect(rig.controller.suggestions, isEmpty);
    });

    test('aunque el geocodificador devuelva más de cinco, no hay más de cinco sugerencias', () async {
      final Rig rig = makeRig();
      final controller = WeatherController(
        location: rig.location,
        geocoding: GreedyGeocodingService(springfields), // ignora count, devuelve las 8
        reverseGeocoding: rig.reverse,
        weather: rig.weather,
        suggestDebounce: const Duration(milliseconds: 10),
      );
      addTearDown(controller.dispose);

      controller.queryChanged('Spring');
      await pause();

      expect(controller.suggestions, hasLength(5));
      expect(controller.suggestions, springfields.take(5).toList());
    });

    test('el error de las sugerencias es silencioso: lista vacía, no tocamos el estado', () async {
      final Rig rig = makeRig();
      rig.geocoding.failure = const ConnectionFailure();

      rig.controller.queryChanged('Par');
      await pause();

      expect(rig.controller.suggestions, isEmpty);
      expect(rig.controller.state, isA<WeatherIdle>());
    });
  });

  group('ex02: condiciones de carrera', () {
    test('una respuesta antigua y lenta no pisa a la nueva', () async {
      final ManualWeatherService manual = ManualWeatherService();
      final Rig rig = makeRig();
      final controller = controllerWith(rig, manual);
      addTearDown(controller.dispose);

      final Future<void> first = controller.select(paris);
      final Future<void> second = controller.select(parma);
      // las respuestas llegan en orden inverso: primero la nueva, luego la antigua
      manual.pending['Parma']!.complete(sampleReport(parma));
      manual.pending['Paris']!.complete(sampleReport(paris));
      await Future.wait([first, second]);

      expect((controller.state as WeatherLoaded).report.place, parma);
    });
  });

  group('ex03: errores y reintento', () {
    test('la ciudad no existe: CityNotFound con el texto escrito, y el mensaje se queda', () async {
      final Rig rig = makeRig();

      await rig.controller.search('Atlantis');
      await pause(100);

      final WeatherFailed failed = rig.controller.state as WeatherFailed;
      expect(failed.failure, isA<CityNotFoundFailure>());
      expect((failed.failure as CityNotFoundFailure).query, 'Atlantis');
    });

    test('una ciudad válida tras el error quita el mensaje', () async {
      final Rig rig = makeRig();
      await rig.controller.search('Atlantis');

      await rig.controller.search('Paris');

      expect(rig.controller.state, isA<WeatherLoaded>());
    });

    test('corte de conexión: el mensaje se queda y al recuperarla desaparece solo', () async {
      final Rig rig = makeRig();
      final List<Type> seen = [];
      rig.controller.addListener(() => seen.add(rig.controller.state.runtimeType));
      rig.weather.failure = const ConnectionFailure();

      await rig.controller.search('Paris');
      expect((rig.controller.state as WeatherFailed).failure, isA<ConnectionFailure>());

      rig.weather.failure = null; // «volvió internet»
      await pause(120); // más que el intervalo de reintento

      expect(rig.controller.state, isA<WeatherLoaded>());
      // entre el error y los datos NO hubo indicador de carga: el mensaje no parpadeó
      expect(seen.where((Type t) => t == WeatherLoading), hasLength(1));
    });

    test('mientras no hay conexión, se reintenta y el mensaje no desaparece', () async {
      final Rig rig = makeRig();
      rig.weather.failure = const ConnectionFailure();

      await rig.controller.search('Paris');
      final int before = rig.weather.requested.length;
      await pause(150);

      expect(rig.weather.requested.length, greaterThan(before)); // se reintentó
      expect(rig.controller.state, isA<WeatherFailed>());
    });

    test('una petición nueva cancela el reintento pendiente', () async {
      final Rig rig = makeRig(retryMs: 50);
      rig.weather.failure = const ConnectionFailure();
      await rig.controller.search('Paris');

      rig.weather.failure = null;
      await rig.controller.select(parma); // antes de que saltara el reintento
      await pause(150);

      expect((rig.controller.state as WeatherLoaded).report.place, parma);
    });

    test('ServerFailure no se reintenta solo', () async {
      final Rig rig = makeRig();
      rig.weather.failure = const ServerFailure(statusCode: 500);

      await rig.controller.search('Paris');
      final int before = rig.weather.requested.length;
      await pause(150);

      expect(rig.weather.requested.length, before);
    });

    test('dispose durante la espera del reintento no lanza excepciones', () async {
      final Rig rig = Rig(retry: const Duration(milliseconds: 20));
      rig.weather.failure = const ConnectionFailure();
      await rig.controller.search('Paris');

      rig.controller.dispose();
      await pause(100); // temporizadores cancelados, no pasa nada nuevo
    });

    test('pérdida de conexión durante la geolocalización: el GPS no se vuelve a consultar al reintentar', () async {
      final Rig rig = makeRig();
      rig.weather.failure = const ConnectionFailure();

      await rig.controller.useCurrentLocation();
      rig.weather.failure = null;
      await pause(120);

      expect(rig.controller.state, isA<WeatherLoaded>());
      expect(rig.location.calls, 1);
    });
  });
}

// Controlador con los dobles de Rig, pero con el servicio del tiempo sustituido.
WeatherController controllerWith(Rig rig, WeatherService weather) =>
    WeatherController(
      location: rig.location,
      geocoding: rig.geocoding,
      reverseGeocoding: rig.reverse,
      weather: weather,
    );
