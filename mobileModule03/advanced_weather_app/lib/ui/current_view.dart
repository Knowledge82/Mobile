import 'package:material_ui/material_ui.dart';

import '../models/weather_report.dart';
import 'formatters.dart';
import 'glass_card.dart';
import 'location_header.dart';
import 'weather_icon.dart';

// Pestaña Currently. Se lee en tres segundos, porque el orden de arriba abajo
// es el orden de importancia, y el tamaño de la fuente indica qué es lo principal:
//   1. dónde (ciudad, región, país);
//   2. qué tiempo hace (icono grande y temperatura muy grande);
//   3. con palabras (descripción);
//   4. viento (lo más pequeño).
class CurrentView extends StatelessWidget {
  const CurrentView({super.key, required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final CurrentWeather current = report.current;

    // Center + SingleChildScrollView + Column(min): centrado mientras haya sitio;
    // en horizontal, con teclado y con fuente grande se desplaza sin overflow.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LocationHeader(place: report.place),
                const SizedBox(height: 24),
                Icon(
                  weatherIcon(current.weatherCode, isDay: current.isDay),
                  size: 96,
                  color: weatherIconColor(current.weatherCode, isDay: current.isDay),
                ),
                const SizedBox(height: 8),
                Text(
                  formatTemperature(current.temperature),
                  style: textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w300),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  current.description,
                  style: textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.air, size: 22),
                    const SizedBox(width: 8),
                    // Flexible: con fuente grande en una pantalla estrecha el texto salta de línea,
                    // en vez de sobresalir por el borde (si no, overflow en el Row).
                    Flexible(
                      child: Text(
                        'Wind: ${formatWind(current.windSpeed)}',
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
