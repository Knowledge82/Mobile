import 'package:http/http.dart' as http;

import '../models/place.dart';
import '../models/weather_report.dart';
import 'http_json.dart';

// «Lugar => pronóstico».
abstract interface class WeatherService {
  // Lanza ConnectionFailure o ServerFailure.
  Future<WeatherReport> fetch(Place place);
}

// Weather Forecast API de Open-Meteo: https://open-meteo.com/en/docs
final class OpenMeteoWeatherService implements WeatherService {
  OpenMeteoWeatherService(this._client);

  final http.Client _client;

  @override
  Future<WeatherReport> fetch(Place place) async {
    final Uri uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${place.coordinates.latitude}',
      'longitude': '${place.coordinates.longitude}',
      'current': 'temperature_2m,weather_code,wind_speed_10m,is_day',
      'hourly': 'temperature_2m,weather_code,wind_speed_10m,is_day',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      // auto: la zona horaria del propio lugar. Sin ella daily no funciona, y las horas
      // serían las de Greenwich.
      'timezone': 'auto',
      'forecast_days': '7',
      // Por defecto ya son °C y km/h, pero lo explícito es mejor que lo implícito.
      'temperature_unit': 'celsius',
      'wind_speed_unit': 'kmh',
    });

    final Map<String, dynamic> json = await getJson(_client, uri);
    return parseResponse(() => _parse(place, json));
  }

  WeatherReport _parse(Place place, Map<String, dynamic> json) {
    // --- ahora ---
    final Map<String, dynamic> current = json['current'] as Map<String, dynamic>;
    final DateTime now = DateTime.parse(current['time'] as String);

    // --- por horas: la respuesta trae 7 días seguidos (168 valores), nosotros necesitamos «hoy» ---
    final Map<String, dynamic> hourly = json['hourly'] as Map<String, dynamic>;
    final List<Object?> hourTimes = hourly['time'] as List<Object?>;
    final List<Object?> hourTemps = hourly['temperature_2m'] as List<Object?>;
    final List<Object?> hourCodes = hourly['weather_code'] as List<Object?>;
    final List<Object?> hourWinds = hourly['wind_speed_10m'] as List<Object?>;
    // is_day: «adorno» opcional (el icono), por eso su ausencia no es un error.
    final List<Object?>? hourDay = hourly['is_day'] as List<Object?>?;

    final List<HourlyWeather> today = [];
    for (int i = 0; i < hourTimes.length; i++) {
      final DateTime time = DateTime.parse(hourTimes[i] as String);
      // «Hoy» se decide por la hora ACTUAL del lugar (current.time),
      // no por el reloj del teléfono: en Tokio y en Barcelona «hoy» es distinto.
      if (time.year == now.year && time.month == now.month && time.day == now.day) {
        today.add(
          HourlyWeather(
            time: time,
            temperature: _number(hourTemps[i]),
            weatherCode: _integer(hourCodes[i]),
            windSpeed: _number(hourWinds[i]),
            isDay: _isDay(hourDay?[i]),
          ),
        );
      }
    }

    // --- por días ---
    final Map<String, dynamic> daily = json['daily'] as Map<String, dynamic>;
    final List<Object?> dayDates = daily['time'] as List<Object?>;
    final List<Object?> dayCodes = daily['weather_code'] as List<Object?>;
    final List<Object?> dayMax = daily['temperature_2m_max'] as List<Object?>;
    final List<Object?> dayMin = daily['temperature_2m_min'] as List<Object?>;

    return WeatherReport(
      place: place,
      current: CurrentWeather(
        temperature: _number(current['temperature_2m']),
        weatherCode: _integer(current['weather_code']),
        windSpeed: _number(current['wind_speed_10m']),
        isDay: _isDay(current['is_day']),
      ),
      hourly: today,
      daily: [
        for (int i = 0; i < dayDates.length; i++)
          DailyWeather(
            date: DateTime.parse(dayDates[i] as String),
            minTemperature: _number(dayMin[i]),
            maxTemperature: _number(dayMax[i]),
            weatherCode: _integer(dayCodes[i]),
          ),
      ],
    );
  }

  // Un número JSON puede venir como 12 (int) y como 12.5 (double): lo convertimos con num.
  // null (sin datos) provoca TypeError y se convierte en ServerFailure.
  double _number(Object? value) => (value as num).toDouble();

  int _integer(Object? value) => (value as num).toInt();

  // 1 = día, 0 = noche. Si falta el valor o es raro: contamos como día (un icono de sol
  // es mejor que tumbar la pantalla por culpa de un adorno).
  bool _isDay(Object? value) => value is num ? value != 0 : true;
}
