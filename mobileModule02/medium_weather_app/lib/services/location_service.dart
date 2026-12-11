import 'dart:async'; // TimeoutException

import 'package:flutter/foundation.dart' show debugPrint; // solo debugPrint, antes fue via material_ui
import 'package:geolocator/geolocator.dart';

import '../failures.dart';
import '../models/coordinates.dart';

// --- EL TRATO ---
// «¿Dónde estamos?» como interfaz: el controlador solo conoce esto, no el paquete geolocator.
// En los tests se pone un doble de prueba (FakeLocationService); en el teléfono, el GPS de verdad.
abstract interface class LocationService {
  // Lanza subclases de WeatherFailure (sin permiso, geolocalización desactivada...).
  Future<Coordinates> currentCoordinates();
}

// --- EL EJECUTOR ---
// prometemos cumplir el trato com implements y override
final class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService({this.timeout = const Duration(seconds: 15)});

  // Cuánto esperar las coordenadas. Sin tiempo límite, la carga sería «eterna» con mala cobertura.
  final Duration timeout;

  @override
  Future<Coordinates> currentCoordinates() async {
    try {
      // 1. ¿Está activada la geolocalización en el sistema? (hablamos de «Ubicación»).
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationServiceDisabledFailure();
      }

      // 2. ¿Hay permiso? Si aún no se ha preguntado (denied), preguntamos:
      //    en la pantalla aparecerá el diálogo del sistema.
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) { // denied != deniedForever
        permission = await Geolocator.requestPermission();
      }

      // 3. Revisamos TODAS las respuestas posibles (el switch sobre un enum debe ser completo).
      // LocationPermission - enum Geolocator
      switch (permission) {
        case LocationPermission.denied:
          throw const LocationDeniedFailure();
        case LocationPermission.deniedForever:
          throw const LocationDeniedForeverFailure();
        case LocationPermission.unableToDetermine:
          throw const LocationUnavailableFailure();
        case LocationPermission.whileInUse: // <- "Mientras se usa la app"
        case LocationPermission.always:
          break; // no hacemos nada, vamos al siguiente paso
      }

      // 4. Las coordenadas en sí. Precisión ALTA: el enunciado exige el GPS del dispositivo y solo este
      //    nivel activa el receptor GPS (con `low` Android puede responder solo con Wi-Fi y antenas).
      //    Dentro de un edificio el sistema recurre a la red; con el permiso «aproximado» devuelve
      //    una posición aproximada, que también nos sirve.
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: timeout,
        ),
      );
      return Coordinates(position.latitude, position.longitude);
    } on WeatherFailure {
      rethrow; // las nuestras, ya listas
    } on TimeoutException {
      throw const LocationUnavailableFailure();
    } on LocationServiceDisabledException {
      throw const LocationServiceDisabledFailure();
    } on PermissionDeniedException {
      throw const LocationDeniedFailure();
    } on Exception catch (error) {
      // Todo lo demás (por ejemplo, falta la entrada en AndroidManifest.xml:
      // PermissionDefinitionsNotFoundException). La app no se cae,
      // y la causa queda en el log para el desarrollador.
      debugPrint('Geolocation failed: $error');
      throw const LocationUnavailableFailure();
    }
  }
}
