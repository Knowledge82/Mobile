import 'place.dart';
import 'weather_code.dart';

// Tiempo «ahora»: temperatura en °C, viento en km/h (las unidades se las pedimos a la API explícitamente).
class CurrentWeather {
  const CurrentWeather({
    required this.temperature,
    required this.weatherCode,
    required this.windSpeed,
    this.isDay = true,
  });

  final double temperature;
  final int weatherCode;
  final double windSpeed;

  // ¿Es de día allí? (campo is_day de la API). Lo necesita el icono: de noche, luna en vez de sol.
  final bool isDay;

  String get description => describeWeatherCode(weatherCode);
}

// Una hora del día de hoy.
class HourlyWeather {
  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.windSpeed,
    this.isDay = true,
  });

  // Hora local DEL LUGAR para el que se pidió el tiempo (no la hora del teléfono).
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final double windSpeed;
  final bool isDay;

  String get description => describeWeatherCode(weatherCode);
}

// Un día de la semana.
class DailyWeather {
  const DailyWeather({
    required this.date,
    required this.minTemperature,
    required this.maxTemperature,
    required this.weatherCode,
  });

  final DateTime date;
  final double minTemperature;
  final double maxTemperature;
  final int weatherCode;

  String get description => describeWeatherCode(weatherCode);
}

// Todo lo que necesitan las tres pestañas, en un solo objeto: lugar + tres cortes del tiempo.
class WeatherReport {
  const WeatherReport({
    required this.place,
    required this.current,
    required this.hourly,
    required this.daily,
  });

  final Place place;
  final CurrentWeather current;
  final List<HourlyWeather> hourly; // solo hoy, hasta 24 registros
  final List<DailyWeather> daily; // hasta 7 días
}
