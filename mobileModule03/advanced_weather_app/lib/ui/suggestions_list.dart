import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../models/place.dart';

// Lista desplegable de sugerencias: «ciudad / región, país».
// Tarjeta blanca con sombra sobre las pestañas (va en un Stack), redondeada y
// pegada arriba. El nombre de la ciudad en negrita y más grande, región y país más pequeños.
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
    final List<Place> shown = places.take(maxSuggestions).toList();

    // Align no «se come» los toques fuera de la lista: los clics que fallan
    // pasan a las pestañas que hay debajo.
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Material(
            color: Colors.white, // opaco: con 98% se transparentaba el contenido de debajo
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias, // el redondeo recorta también el resalte del toque
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: shown.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(height: 1, indent: 56),
              itemBuilder: (BuildContext context, int index) {
                final Place place = shown[index];
                return ListTile(
                  leading: const Icon(Icons.location_city, color: Color(0xFF1565C0)),
                  title: Text(
                    place.name,
                    style: const TextStyle(
                      color: Color(0xDE000000),
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: place.subtitle.isEmpty
                      ? null
                      : Text(
                          place.subtitle,
                          style: const TextStyle(color: Color(0x99000000)),
                        ),
                  onTap: () => onSelected(place),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
