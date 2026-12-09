# weather_app

Aplicación del tiempo (Piscine Mobile, módulo 01: «Structure and Logic»).
Es un solo proyecto para los dos ejercicios: ex00 (barra inferior de pestañas) y ex01
(barra superior: búsqueda y geolocalización). El repositorio contiene el estado tras ex01.

Las carpetas de plataforma (`android/`, etc.) las crea `flutter create`.

## Archivos

| Archivo | Qué contiene |
|---|---|
| `lib/main.dart` | `main`, `WeatherApp` (MaterialApp, tema) |
| `lib/home_page.dart` | `HomePage`: estado «qué se buscó», esqueleto Scaffold, pestañas |
| `lib/search_app_bar.dart` | `SearchAppBar`: campo de búsqueda + botón de geolocalización |
| `lib/tab_page.dart` | `TabPage`: contenido de una pestaña |
| `lib/weather_tab.dart` | `WeatherTab`: enum de pestañas (nombre, icono) |
| `lib/search_request.dart` | `SearchRequest`: clase sealed «texto o geolocalización» |
| `test/widget_test.dart` | tests de widgets |

## Ejecución

    flutter pub get
    flutter analyze
    flutter test
    flutter run
