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
//
// Dos disposiciones con el mismo contenido y la misma jerarquía:
//   - normal: una columna (teléfono en vertical, tableta, ventana grande);
//   - compacta: dos columnas (icono y temperatura | lugar, descripción y viento), para
//     cuando la altura útil es pequeña pero hay ancho, es decir, un teléfono en horizontal.
//     Así todo cabe en pantalla sin desplazar.
class CurrentView extends StatelessWidget {
  const CurrentView({super.key, required this.report});

  final WeatherReport report;

  // Disposición compacta: solo si hay ANCHO de sobra, falta ALTURA y la fuente no está muy ampliada.
  // (Con fuente grande o en un teléfono estrecho, la columna normal con desplazamiento es más segura.)
  static const double _compactMinWidth = 560;
  static const double _compactMaxHeight = 500;
  static const double _compactMaxTextScale = 1.3;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder dice cuánto sitio nos da la pestaña (no la pantalla entera).
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool compact =
            constraints.maxWidth >= _compactMinWidth &&
            constraints.maxHeight < _compactMaxHeight &&
            MediaQuery.textScalerOf(context).scale(16) <= 16 * _compactMaxTextScale;

        // Center + SingleChildScrollView + Column(min): centrado mientras haya sitio;
        // con teclado y con fuente grande se desplaza sin overflow.
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: compact ? 720 : 480),
              child: GlassCard(
                padding: compact
                    ? const EdgeInsets.symmetric(horizontal: 32, vertical: 16)
                    : const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                child: compact ? _compactLayout(context) : _columnLayout(context),
              ),
            ),
          ),
        );
      },
    );
  }

  // Una columna: lugar, icono, temperatura, descripción, viento.
  Widget _columnLayout(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final CurrentWeather current = report.current;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LocationHeader(place: report.place),
        const SizedBox(height: 24),
        _icon(current, 96),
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
        _wind(textTheme, current),
      ],
    );
  }

  // Dos columnas: a la izquierda el tiempo (icono y temperatura), a la derecha el texto.
  Widget _compactLayout(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final CurrentWeather current = report.current;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _icon(current, 72),
            const SizedBox(height: 4),
            Text(
              formatTemperature(current.temperature),
              style: textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w300),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        const SizedBox(width: 32),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LocationHeader(place: report.place),
              const SizedBox(height: 12),
              Text(
                current.description,
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              _wind(textTheme, current),
            ],
          ),
        ),
      ],
    );
  }

  Widget _icon(CurrentWeather current, double size) => Icon(
    weatherIcon(current.weatherCode, isDay: current.isDay),
    size: size,
    color: weatherIconColor(current.weatherCode, isDay: current.isDay),
  );

  Widget _wind(TextTheme textTheme, CurrentWeather current) => Row(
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
  );
}
