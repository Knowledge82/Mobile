import 'package:material_ui/material_ui.dart';

import '../failures.dart';
import 'glass_card.dart';

// Mensaje de error en medio de la pestaña. Se queda hasta que lo sustituyan los datos.
class MessageView extends StatelessWidget {
  const MessageView({super.key, required this.failure});

  final WeatherFailure failure;

  // switch sobre una clase sealed: el compilador vigila que haya icono para cada error.
  IconData get _icon => switch (failure) {
    LocationDeniedFailure() ||
    LocationDeniedForeverFailure() ||
    LocationServiceDisabledFailure() ||
    LocationUnavailableFailure() => Icons.location_off,
    CityNotFoundFailure() => Icons.search_off,
    ConnectionFailure() => Icons.cloud_off,
    ServerFailure() => Icons.error_outline,
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    // El mensaje va sobre el «cristal»: se lee sobre cualquier fondo. El icono con el color de error
    // (en el tema oscuro es rosa claro, contrastado), el texto con el color claro habitual.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_icon, size: 48, color: theme.colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  failure.message,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
