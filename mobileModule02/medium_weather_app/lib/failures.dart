// Todo lo que puede salir mal, como TIPOS (y no como una «cadena de error»).
//
// sealed: la lista de variantes está cerrada, por eso el compilador obliga a
// completar cualquier switch sobre WeatherFailure. No se puede olvidar un error nuevo.
//
// `implements Exception`: son excepciones de verdad; las lanzan (throw) los servicios
// y las captura el controlador. Llegan a la interfaz ya como datos (WeatherFailed).
sealed class WeatherFailure implements Exception {
  const WeatherFailure();

  // Texto para el usuario (en inglés: es el idioma de la interfaz de la app).
  String get message;
}

// 2 grupos de fallos:
// 1) --- geolocalización ---

// El usuario pulsó «Denegar» (se puede preguntar otra vez).
final class LocationDeniedFailure extends WeatherFailure {
  const LocationDeniedFailure();

  @override
  String get message =>
      'No access to your location: permission was denied. '
      'Enter a city name in the search bar to get the weather.';
}

// «No volver a preguntar» (o bloqueo desde los ajustes): el diálogo del sistema ya no aparecerá.
final class LocationDeniedForeverFailure extends WeatherFailure {
  const LocationDeniedForeverFailure();

  @override
  String get message =>
      'No access to your location: permission is blocked. '
      'Allow it in the app settings or enter a city name in the search bar.';
}

// La geolocalización está desactivada en el panel de ajustes rápidos.
final class LocationServiceDisabledFailure extends WeatherFailure {
  const LocationServiceDisabledFailure();

  @override
  String get message =>
      'Location services are turned off on this device. '
      'Turn them on or enter a city name in the search bar.';
}

// No se pudo determinar la ubicación: tiempo de espera agotado, sin satélites, fallo raro del plugin.
final class LocationUnavailableFailure extends WeatherFailure {
  const LocationUnavailableFailure();

  @override
  String get message =>
      'Could not determine your location. '
      'Try the geolocation button again or enter a city name.';
}

// 2) --- red ---

// Esa ciudad no existe (el servicio devolvió una lista vacía).
final class CityNotFoundFailure extends WeatherFailure {
  const CityNotFoundFailure(this.query);

  final String query;

  @override
  String get message =>
      'City "$query" was not found. Check the name and try again.';
}

// Sin conexión con el servidor: no hay internet, tiempo de espera agotado, corte.
final class ConnectionFailure extends WeatherFailure {
  const ConnectionFailure();

  @override
  String get message =>
      'Connection problem: the weather service is unreachable. '
      'Check your internet connection (retrying automatically).';
}

// El servidor respondió, pero no lo esperado: código distinto de 200 o JSON incomprensible.
final class ServerFailure extends WeatherFailure {
  const ServerFailure({this.statusCode});

  final int? statusCode;

  @override
  String get message =>
      'The weather service returned an unexpected answer. '
      'Please try again later.';
}
