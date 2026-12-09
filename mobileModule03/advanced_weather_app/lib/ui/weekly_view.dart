import 'package:material_ui/material_ui.dart';

import '../models/weather_report.dart';
import 'chart_list_page.dart';
import 'formatters.dart';
import 'glass_card.dart';
import 'line_chart.dart';
import 'location_header.dart';
import 'weather_icon.dart';

// Pestaña Weekly: lugar, gráfico de dos curvas (mínimo y máximo por días)
// y lista por días de la semana.
class WeeklyView extends StatelessWidget {
  const WeeklyView({super.key, required this.report});

  final WeatherReport report;

  static const Color _maxColor = Color(0xFFFF9F5A); // cálida: máximo
  static const Color _minColor = Color(0xFF7CC4FF); // fría: mínimo

  @override
  Widget build(BuildContext context) {
    final List<DailyWeather> days = report.daily;

    return ChartListPage(
      // La cabecera también va sobre «cristal»: sin él, el texto claro en una zona brillante del fondo
      // (junto al horizonte) se lee mal (contraste de unos 3:1 en lugar de 7:1).
      header: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        radius: 16,
        child: LocationHeader(place: report.place),
      ),
      chart: GlassCard(
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
        child: LineChart(
          semanticsLabel: 'Minimum and maximum temperature for the next ${days.length} days',
          formatY: formatAxisTemperature,
          xLabels: [for (final DailyWeather d in days) formatWeekdayShort(d.date)],
          series: [
            ChartSeries(
              label: 'Max',
              values: [for (final DailyWeather d in days) d.maxTemperature],
              color: _maxColor,
            ),
            ChartSeries(
              label: 'Min',
              values: [for (final DailyWeather d in days) d.minTemperature],
              color: _minColor,
            ),
          ],
        ),
      ),
      itemCount: days.length,
      itemBuilder: (BuildContext context, int index) {
        final DailyWeather day = days[index];
        return GlassCard(
          margin: const EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.zero,
          radius: 16,
          child: ListTile(
            leading: Icon(
              weatherIcon(day.weatherCode),
              color: weatherIconColor(day.weatherCode),
              size: 32,
            ),
            title: Text(formatWeekday(day.date)),
            subtitle: Text(day.description),
            trailing: Text(
              'min ${formatTemperature(day.minTemperature)}\n'
              'max ${formatTemperature(day.maxTemperature)}',
              textAlign: TextAlign.end,
            ),
          ),
        );
      },
    );
  }
}
