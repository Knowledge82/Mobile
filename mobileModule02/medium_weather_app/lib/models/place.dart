import 'coordinates.dart';

// Lugar en el mapa: lo que el usuario ve como «ciudad, región, país».
class Place {
  const Place({
    required this.name,
    required this.coordinates,
    this.region,
    this.country,
  });

  // Lugar del que solo se conocen las coordenadas (el geocodificador inverso no respondió).
  // Aun así se puede pedir el tiempo por coordenadas, y en pantalla saldrá «41.3874, 2.1686».
  factory Place.atCoordinates(Coordinates coordinates) =>
      Place(name: coordinates.toString(), coordinates: coordinates);

  final String name;
  final String? region; // admin1 en Open-Meteo: comunidad, provincia, estado...
  final String? country;
  final Coordinates coordinates;

  // «Île-de-France, France»: todo lo que haya, salvo el nombre. Vacío si no hay nada.
  String get subtitle => [
    if (region != null && region!.isNotEmpty) region!,
    if (country != null && country!.isNotEmpty) country!,
  ].join(', ');

  @override
  String toString() => subtitle.isEmpty ? name : '$name, $subtitle';
}
