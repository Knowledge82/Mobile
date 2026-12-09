import '../failures.dart';
import '../models/weather_report.dart';

// Qué mostrar en las pestañas. Exactamente una de cuatro: «vacío», «cargando»,
// «hay datos» o «error». Es el heredero de la idea de SearchRequest del módulo 01:
// «una cosa u otra» se describe con un TIPO, y no con un conjunto de banderas.
sealed class WeatherState {
  const WeatherState();
}

// Aún no se pidió nada (el instante entre crear la pantalla y la primera petición).
final class WeatherIdle extends WeatherState {
  const WeatherIdle();
}

final class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

final class WeatherLoaded extends WeatherState {
  const WeatherLoaded(this.report);

  final WeatherReport report;
}

final class WeatherFailed extends WeatherState {
  const WeatherFailed(this.failure);

  final WeatherFailure failure;
}
