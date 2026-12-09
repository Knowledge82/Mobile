// Números que determinan el comportamiento de la app y que conviene cambiar en un solo sitio.

// Cuántas sugerencias mostramos a la vez (requisito del enunciado: no más de 5).
// La limitación está en dos sitios: el controlador pide al geocodificador no más de
// ese número y recorta la respuesta, y el widget de la lista aplica otra vez take() como
// última barrera.
const int maxSuggestions = 5;
