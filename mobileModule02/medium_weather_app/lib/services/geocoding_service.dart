import 'package:http/http.dart' as http;

import '../failures.dart';
import '../models/coordinates.dart';
import '../models/place.dart';
import 'http_json.dart';

// «Nombre => lugares»: búsqueda de una ciudad por texto.
abstract interface class GeocodingService {
  // Devuelve hasta [count] lugares que encajen (lista vacía = no se encontró nada).
  // Lanza ConnectionFailure o ServerFailure.
  Future<List<Place>> search(String query, {int count = 5});
}

// Geocoding API de Open-Meteo: https://open-meteo.com/en/docs/geocoding-api
final class OpenMeteoGeocodingService implements GeocodingService {
  OpenMeteoGeocodingService(this._client);

  final http.Client _client;

  @override
  Future<List<Place>> search(String query, {int count = 5}) async {
    // Uri.https escapa los parámetros solo: «São Paulo, Brazil» sale como corresponde.
    final Uri uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '$count',
      'language': 'en',
      'format': 'json',
    });

    final Map<String, dynamic> json;
    try {
      json = await getJson(_client, uri);
    } on ServerFailure catch (failure) {
      // Aquí 400 significa «estos parámetros no son válidos» (por ejemplo, un nombre demasiado
      // largo). Para el usuario eso es «esa ciudad no existe».
      if (failure.statusCode == 400) {
        return const [];
      }
      rethrow;
    }

    // Si no se encontró nada, la clave `results` simplemente no viene en la respuesta.
    final Object? results = json['results'];
    if (results == null) {
      return const [];
    }

    return parseResponse(
      () => [
        for (final Object? item in results as List<Object?>)
          _placeFrom(item as Map<String, dynamic>),
      ],
    );
  }

  Place _placeFrom(Map<String, dynamic> json) => Place(
    name: json['name'] as String,
    region: json['admin1'] as String?,
    country: json['country'] as String?,
    coordinates: Coordinates(
      (json['latitude'] as num).toDouble(),
      (json['longitude'] as num).toDouble(),
    ),
  );
}
