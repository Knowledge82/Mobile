import 'package:http/http.dart' as http;

import '../failures.dart';
import '../models/coordinates.dart';
import '../models/place.dart';
import 'http_json.dart';

// «Coordenadas => lugar»: de qué ciudad se trata.
// Open-Meteo NO tiene esa consulta (su geocodificador solo busca por nombre),
// por eso usamos otro servicio.
abstract interface class ReverseGeocodingService {
  Future<Place> lookup(Coordinates coordinates);
}

// BigDataCloud, consulta «client-side» gratuita y sin clave:
// https://www.bigdatacloud.com/docs/api/free-reverse-geocode-to-city-api
// Condiciones: hay que llamar desde el dispositivo del usuario para SU ubicación actual
// (justo nuestro caso), no desde un servidor ni por lotes.
final class BigDataCloudReverseGeocodingService
    implements ReverseGeocodingService {
  BigDataCloudReverseGeocodingService(this._client);

  final http.Client _client;

  @override
  Future<Place> lookup(Coordinates coordinates) async {
    final Uri uri = Uri.https(
      'api.bigdatacloud.net',
      '/data/reverse-geocode-client',
      {
        'latitude': '${coordinates.latitude}',
        'longitude': '${coordinates.longitude}',
        'localityLanguage': 'en',
      },
    );

    final Map<String, dynamic> json = await getJson(_client, uri);

    return parseResponse(() {
      // city a veces es una cadena vacía (¡no null!); entonces usamos locality.
      final String name = _firstNotEmpty(json['city'], json['locality']);
      if (name.isEmpty) {
        throw const FormatException('no city name'); // se convertirá en ServerFailure
      }
      return Place(
        name: name,
        region: _firstNotEmpty(json['principalSubdivision']),
        country: _firstNotEmpty(json['countryName']),
        coordinates: coordinates,
      );
    });
  }

  // Primera cadena no vacía de los candidatos; si no, ''.
  String _firstNotEmpty(Object? a, [Object? b]) {
    for (final Object? value in [a, b]) {
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return '';
  }
}
