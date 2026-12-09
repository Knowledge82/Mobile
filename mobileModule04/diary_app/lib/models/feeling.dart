// «Estado de ánimo del día»: cinco niveles, de «muy bien» a «muy mal».
//
// En la base guardamos el NOMBRE del valor (la cadena 'satisfied'), no un número: si mañana
// reordenamos los valores o añadimos uno nuevo, las entradas antiguas seguirán siendo correctas.
// En la imagen del enunciado el campo de estado de ánimo se llama icon y guarda la cadena «satisfied».
enum Feeling {
  verySatisfied('Very happy'),
  satisfied('Happy'),
  neutral('Neutral'),
  dissatisfied('Sad'),
  veryDissatisfied('Very sad');

  const Feeling(this.label);

  // Etiqueta para personas (en pantalla y en las descripciones del lector de pantalla).
  final String label;

  // Valor de la base -> Feeling. Un valor desconocido o vacío no debe
  // tumbar la lista: tomamos «neutral» (una entrada «rara» no estropea las demás).
  static Feeling fromName(Object? name) {
    for (final Feeling feeling in Feeling.values) {
      if (feeling.name == name) return feeling;
    }
    return Feeling.neutral;
  }
}
