// «Qué se buscó exactamente»: o el texto del campo, o la geolocalización.
//
// sealed (Dart 3): el compilador solo conoce a los herederos que están en
// este archivo, así que un switch sobre SearchRequest está obligado a cubrir
// TODOS los casos. Si aparece una tercera variante (por ejemplo, elegir una
// ciudad de una lista), el compilador mismo señalará todos los sitios que
// hay que completar.
sealed class SearchRequest {
  const SearchRequest();

  // Qué se muestra en las pestañas. switch como expresión: cada rama es un
  // valor.
  String get label => switch (this) {
    TextSearch(:final query) => query,
    GeolocationSearch() => 'Geolocation',
  };
}

// Búsqueda por texto. query ya viene recortado por los bordes y no está
// vacío (ver SearchAppBar).
final class TextSearch extends SearchRequest {
  const TextSearch(this.query);

  final String query;
}

// Búsqueda por geolocalización. Aún no hay datos: las coordenadas llegarán
// en el módulo 02.
final class GeolocationSearch extends SearchRequest {
  const GeolocationSearch();
}
