import 'package:material_ui/material_ui.dart';

import '../models/weather_report.dart';
import 'formatters.dart';
import 'location_header.dart';

// Pestaña Currently: lugar, temperatura, descripción, viento.
class CurrentView extends StatelessWidget {
  const CurrentView({super.key, required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final CurrentWeather current = report.current;

    // El mismo recurso que en el módulo 01: Center + SingleChildScrollView + Column(min).
    // El modo horizontal, el teclado y una fuente grande no producen overflow, sino que hacen scroll.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LocationHeader(place: report.place),
            const SizedBox(height: 24),
            Text(
              formatTemperature(current.temperature),
              style: textTheme.displayMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              current.description,
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Wind: ${formatWind(current.windSpeed)}',
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
