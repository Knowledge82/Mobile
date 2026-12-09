import 'package:material_ui/material_ui.dart';

import '../models/place.dart';

// Lista desplegable de sugerencias: «ciudad / región, país».
// Va encima de las pestañas (en un Stack), por eso se pega arriba sola y no
// pasa de 320 px de alto: más largo no ocurre (no hay más de 5 sugerencias).
class SuggestionsList extends StatelessWidget {
  const SuggestionsList({
    super.key,
    required this.places,
    required this.onSelected,
  });

  final List<Place> places;
  final ValueChanged<Place> onSelected;

  @override
  Widget build(BuildContext context) {
    // Align no «se come» los toques fuera de la lista: los clics que fallan
    // pasan a las pestañas que hay debajo.
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 320),
        child: Material(
          elevation: 4,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: places.length,
            itemBuilder: (BuildContext context, int index) {
              final Place place = places[index];
              return ListTile(
                leading: const Icon(Icons.location_city),
                title: Text(place.name),
                subtitle: place.subtitle.isEmpty ? null : Text(place.subtitle),
                onTap: () => onSelected(place),
              );
            },
          ),
        ),
      ),
    );
  }
}
