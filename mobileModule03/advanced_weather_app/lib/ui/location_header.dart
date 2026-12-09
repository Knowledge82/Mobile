import 'package:material_ui/material_ui.dart';

import '../models/place.dart';

// «Barcelona / Catalonia, Spain»: encabezado sobre los datos de cada pestaña.
class LocationHeader extends StatelessWidget {
  const LocationHeader({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          place.name,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
          maxLines: 2, // un nombre larguísimo no debe comerse toda la pantalla
          overflow: TextOverflow.ellipsis,
        ),
        if (place.subtitle.isNotEmpty)
          Text(
            place.subtitle,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
