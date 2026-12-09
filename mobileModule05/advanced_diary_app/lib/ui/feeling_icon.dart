import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';

// Icono y color del estado de ánimo. El color es una pista, no el único indicador:
// cada valor tiene su propio ICONO (una cara) y su propia ETIQUETA.
IconData feelingIcon(Feeling feeling) => switch (feeling) {
  Feeling.verySatisfied => Icons.sentiment_very_satisfied,
  Feeling.satisfied => Icons.sentiment_satisfied,
  Feeling.neutral => Icons.sentiment_neutral,
  Feeling.dissatisfied => Icons.sentiment_dissatisfied,
  Feeling.veryDissatisfied => Icons.sentiment_very_dissatisfied,
};

Color feelingColor(Feeling feeling) => switch (feeling) {
  Feeling.verySatisfied => const Color(0xFF2E7D32), // verde oscuro
  Feeling.satisfied => const Color(0xFF7CB342), // verde lima
  Feeling.neutral => const Color(0xFFF9A825), // ámbar
  Feeling.dissatisfied => const Color(0xFFEF6C00), // naranja
  Feeling.veryDissatisfied => const Color(0xFFC62828), // rojo
};
