// Par «latitud, longitud» en grados (sistema WGS84, el mismo de GPS y de Open-Meteo).
//
// Clase propia y pequeña en lugar de Position de geolocator: así el resto del
// programa no depende del paquete de geolocalización (y los tests funcionan sin él).
class Coordinates {
  const Coordinates(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  // «41.3874, 2.1686»: 4 decimales son unos 10 metros, de sobra para una ciudad.
  @override
  String toString() =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  // Igualdad por valor: la necesitan los tests (expect(a, b)) y la comparación de estados.
  // sin redefinir se comparan referencias a objetos
  @override
  bool operator ==(Object other) =>
      other is Coordinates &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
