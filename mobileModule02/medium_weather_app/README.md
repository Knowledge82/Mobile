# medium_weather_app

Aplicación del tiempo con datos reales (Piscine Mobile, módulo 02: «API and Data Management»).
Un solo proyecto para los cuatro ejercicios: ex00 (geolocalización por GPS), ex01 (búsqueda de
ciudades y sugerencias), ex02 (datos en las pestañas) y ex03 (gestión de errores). El repositorio
contiene el estado final, después de ex03.

El proyecto continúa `weather_app` del módulo 01 (el enunciado pide copiarlo en un proyecto nuevo):
la barra superior, las tres pestañas (Currently, Today, Weekly) y la barra inferior son las mismas.

## Qué hace

- Al arrancar, y con el botón de geolocalización, obtiene la ubicación **por GPS del dispositivo**
  (sin servicios externos de geolocalización) y pide el permiso al usuario. Si se deniega, la app
  sigue funcionando e informa de que no hay acceso a la ubicación.
- Búsqueda de ciudades con lista de sugerencias (ciudad, región, país) mediante la Geocoding API
  de Open-Meteo. Para ir de coordenadas a nombre de ciudad se usa BigDataCloud, porque Open-Meteo
  no ofrece geocodificación inversa.
- El tiempo viene de la Weather Forecast API de Open-Meteo: ahora (temperatura en °C, descripción,
  viento en km/h), por horas (hoy) y por días (semana).
- Si buscamos, nos quedamos en la misma pestaña; al cambiar de pestaña se ve siempre el último
  resultado.
- Errores: ciudad inexistente y fallo de conexión. El mensaje se queda en pantalla hasta que se
  escribe una ciudad válida o vuelve la conexión (en ese caso la app reintenta sola).

## Estructura

    lib/
      main.dart                 montaje: servicios reales -> controlador -> pantalla
      failures.dart             todos los errores como clase sealed (con su texto para el usuario)
      models/                   Coordinates, Place, WeatherReport, códigos de tiempo
      services/                 GPS, geocodificador, geocodificador inverso, pronóstico (interfaz + implementación)
      state/                    WeatherState (sealed) y WeatherController (ChangeNotifier)
      ui/                       pantallas y widgets
    test/                       servicios con MockClient, controlador con dobles de prueba, tests de widgets

## Permisos de Android

`android/app/src/main/AndroidManifest.xml` declara `INTERNET`, `ACCESS_COARSE_LOCATION` y
`ACCESS_FINE_LOCATION`. Sin esas líneas el sistema ni siquiera permite preguntar al usuario.

## Ejecución

    flutter pub get
    flutter analyze
    flutter test
    flutter run -d <dispositivo>

Tras añadir o cambiar un plugin hace falta un reinicio completo de la app (no basta con hot reload).
