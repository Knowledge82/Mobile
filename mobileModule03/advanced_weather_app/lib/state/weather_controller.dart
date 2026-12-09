// Los campos privados se inicializan en la lista de inicializadores (y no con `this._x`)
// a propósito: los parámetros con nombre públicos (location, geocoding...) son los que usan los tests.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../config.dart';
import '../failures.dart';
import '../models/coordinates.dart';
import '../models/place.dart';
import '../models/weather_report.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/reverse_geocoding_service.dart';
import '../services/weather_service.dart';
import 'weather_state.dart';

// «Cerebro» de la app: guarda el estado (qué mostrar y qué sugerencias hay),
// sabe hacer cuatro acciones (geolocalización, búsqueda por texto, elegir una sugerencia,
// escribir texto) y avisa a la pantalla de los cambios (ChangeNotifier).
//
// Los widgets no saben nada de red ni de GPS: llaman a los métodos y se redibujan.
class WeatherController extends ChangeNotifier {
  WeatherController({
    required LocationService location,
    required GeocodingService geocoding,
    required ReverseGeocodingService reverseGeocoding,
    required WeatherService weather,
    this.suggestDebounce = const Duration(milliseconds: 300),
    this.retryInterval = const Duration(seconds: 10),
  }) : _location = location,
       _geocoding = geocoding,
       _reverse = reverseGeocoding,
       _weather = weather;

  final LocationService _location;
  final GeocodingService _geocoding;
  final ReverseGeocodingService _reverse;
  final WeatherService _weather;

  // Pausa tras el último carácter, antes de ir a buscar sugerencias.
  final Duration suggestDebounce;

  // Cuánto esperar para repetir la petición tras perder la conexión.
  final Duration retryInterval;

  // ---------------------------------------------------------------- estado

  WeatherState _state = const WeatherIdle();
  WeatherState get state => _state;

  List<Place> _suggestions = const [];
  List<Place> get suggestions => _suggestions;

  // «Números de turno» de las peticiones: una respuesta se acepta solo si su número aún es el último.
  // Así una respuesta antigua y lenta no pisa a la nueva (condición de carrera).
  int _requestId = 0;
  int _suggestId = 0;

  Timer? _retryTimer;
  Timer? _debounceTimer;
  bool _disposed = false;

  // ----------------------------------------------------------------- acciones

  // El tiempo por GPS. Se llama al arrancar y con el botón de geolocalización.
  Future<void> useCurrentLocation() {
    _clearSuggestions();
    Coordinates? known; // guardamos las coordenadas para no pedir el GPS otra vez al reintentar
    return _run(() async {
      final Coordinates coordinates = known ??= await _location.currentCoordinates();
      final Place place = await _placeAt(coordinates);
      return _weather.fetch(place);
    });
  }

  // Búsqueda «sin elegir de la lista»: tomamos lo primero que encontró el geocodificador.
  Future<void> search(String text) {
    final String query = text.trim();
    _clearSuggestions();
    if (query.isEmpty) {
      return Future.value(); // ignoramos la búsqueda vacía: la pantalla se queda como estaba
    }
    return _run(() async {
      final List<Place> found = await _geocoding.search(query, count: 1);
      if (found.isEmpty) {
        throw CityNotFoundFailure(query);
      }
      return _weather.fetch(found.first);
    });
  }

  // El usuario eligió una ciudad de la lista de sugerencias.
  Future<void> select(Place place) {
    _clearSuggestions();
    return _run(() => _weather.fetch(place));
  }

  // El usuario escribe: actualizamos las sugerencias (con retraso, ver suggestDebounce).
  void queryChanged(String text) {
    _debounceTimer?.cancel();
    final String query = text.trim();
    final int id = ++_suggestId;

    // Con 0 y 1 carácter el geocodificador no devuelve nada: no gastamos peticiones.
    if (query.length < 2) {
      _setSuggestions(const []);
      return;
    }
    _debounceTimer = Timer(suggestDebounce, () => _loadSuggestions(query, id));
  }

  // --------------------------------------------------------------- cocina interna

  // «Envoltorio» común de cualquier petición del tiempo: carga, resultado, error, reintento.
  Future<void> _run(Future<WeatherReport> Function() job, {bool silent = false}) async {
    final int id = ++_requestId; // una petición nueva invalida todas las anteriores
    _retryTimer?.cancel();
    if (!silent) {
      _emit(const WeatherLoading());
    }

    try {
      final WeatherReport report = await job();
      if (id != _requestId) return; // mientras esperábamos, empezó algo más reciente
      _emit(WeatherLoaded(report));
    } on WeatherFailure catch (failure) {
      if (id != _requestId) return;
      _emit(WeatherFailed(failure));
      // Se perdió la conexión: el mensaje se queda en pantalla y nosotros reintentamos en silencio.
      // En cuanto salga bien, _emit(WeatherLoaded) sustituirá el mensaje por los datos.
      if (failure is ConnectionFailure && !_disposed) {
        _retryTimer = Timer(retryInterval, () => _run(job, silent: true));
      }
    } on Object catch (error, stack) {
      // Red de seguridad: un error imprevisto no debe dejar la pantalla en carga eterna.
      debugPrint('Unexpected error: $error\n$stack');
      if (id != _requestId) return;
      _emit(const WeatherFailed(ServerFailure()));
    }
  }

  // Nombre del lugar a partir de las coordenadas. Si el geocodificador «falla», no pasa nada:
  // el tiempo se puede obtener igualmente por coordenadas, y se muestran como cifras.
  // Pero la pérdida de conexión (ConnectionFailure) se propaga: repetiremos todo.
  Future<Place> _placeAt(Coordinates coordinates) async {
    try {
      return await _reverse.lookup(coordinates);
    } on ServerFailure {
      return Place.atCoordinates(coordinates);
    }
  }

  Future<void> _loadSuggestions(String query, int id) async {
    try {
      final List<Place> found = await _geocoding.search(query, count: maxSuggestions);
      if (id != _suggestId) return; // obsoleto: el usuario ya siguió escribiendo
      // take: aunque el servicio devuelva más de lo pedido, mostramos como máximo 5.
      _setSuggestions(found.take(maxSuggestions).toList());
    } on WeatherFailure {
      // Las sugerencias son una comodidad, no una función: ante un error simplemente ocultamos la lista.
      // El mensaje de error el usuario lo verá al buscar de verdad.
      if (id != _suggestId) return;
      _setSuggestions(const []);
    }
  }

  void _clearSuggestions() {
    _debounceTimer?.cancel();
    _suggestId++; // invalidar las peticiones de sugerencias que ya van en camino
    _setSuggestions(const []);
  }

  void _setSuggestions(List<Place> places) {
    if (_suggestions.isEmpty && places.isEmpty) return; // no hay nada que cambiar
    _suggestions = places;
    _notify();
  }

  void _emit(WeatherState state) {
    _state = state;
    _notify();
  }

  // Tras dispose(), notifyListeners() lanza un error, y las respuestas de la red
  // pueden llegar más tarde. Por eso todo lo que notifica cambios pasa por este método.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    _debounceTimer?.cancel();
    super.dispose();
  }
}
