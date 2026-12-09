import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'services/geocoding_service.dart';
import 'services/location_service.dart';
import 'services/reverse_geocoding_service.dart';
import 'services/weather_service.dart';
import 'state/weather_controller.dart';
import 'ui/app_background.dart';
import 'ui/home_page.dart';

// «Sala de montaje» de la app: aquí, y solo aquí, se crean los servicios reales
// y se unen en el controlador. Todo lo demás recibe lo ya hecho desde fuera
// (inyección de dependencias), por eso en los tests se pueden poner dobles de prueba.
void main() {
  // Un solo cliente HTTP para toda la app (mantiene conexiones abiertas y conviene reutilizarlas).
  // No hace falta cerrarlo: vive mientras viva la app.
  final http.Client client = http.Client();

  runApp(
    WeatherApp(
      controller: WeatherController(
        location: const GeolocatorLocationService(),
        geocoding: OpenMeteoGeocodingService(client),
        reverseGeocoding: BigDataCloudReverseGeocodingService(client),
        weather: OpenMeteoWeatherService(client),
      ),
    ),
  );
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key, required this.controller});

  final WeatherController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather',
      debugShowCheckedModeBanner: false,
      // Tema oscuro: el texto claro sobre un fondo de imagen oscurecido se lee mejor.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      // builder envuelve TODA la app (el navegador y todas las pantallas) una sola vez:
      // aquí, y solo aquí, aparece el fondo. Las pestañas no lo crean ni lo cambian.
      builder: (BuildContext context, Widget? child) =>
          AppBackground(child: child ?? const SizedBox.shrink()),
      home: HomePage(controller: controller),
    );
  }
}
