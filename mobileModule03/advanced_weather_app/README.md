# advanced_weather_app

Aplicación del tiempo con diseño cuidado (Piscine Mobile, módulo 03: «Design»).
Un solo proyecto para los cinco ejercicios: ex00 (barra de búsqueda), ex01 (fondo), ex02 (pestaña
Currently), ex03 (pestaña Today con gráfico) y ex04 (pestaña Weekly con gráfico). El repositorio
contiene el estado final, después de ex04.

El proyecto continúa `medium_weather_app` del módulo 02 (el enunciado pide copiarlo en una carpeta
nueva). La lógica (GPS, búsqueda, pronóstico, errores) es la misma; cambia el aspecto y se añaden
iconos, gráficos y días de la semana.

## Qué hay de nuevo respecto al módulo 02

    lib/
      config.dart               maxSuggestions = 5 (un único sitio para «no más de 5 sugerencias»)
      ui/
        app_background.dart     fondo: UNA sola vez, en MaterialApp.builder, bajo todas las pantallas
        glass_card.dart         placa oscura semitransparente («cristal») para mejorar la legibilidad
        weather_icon.dart       código de tiempo WMO (+ día/noche) -> icono y su color
        line_chart.dart         gráfico de líneas propio (CustomPainter), con 1 o 2 curvas
        chart_math.dart         aritmética del gráfico (divisiones bonitas del eje, etiquetas, coordenadas)
        chart_list_page.dart    esqueleto de Today/Weekly: cabecera + gráfico + lista desplazable
        search_app_bar.dart     campo vivo, cruz para borrar, botón de geolocalización bien visible
        suggestions_list.dart   sugerencias: tarjeta blanca, hasta 5
        current_view.dart / today_view.dart / weekly_view.dart   pestañas
    assets/images/background.jpg  fondo (generado con el script tools/make_background.py)

## Permisos de Android

`android/app/src/main/AndroidManifest.xml` declara `INTERNET`, `ACCESS_COARSE_LOCATION` y
`ACCESS_FINE_LOCATION` (igual que en el módulo 02).

## Ejecución

    flutter pub get
    flutter analyze
    flutter test
    flutter run -d <dispositivo>

La belleza no se puede comprobar automáticamente: tras `flutter test`, mira siempre la aplicación
en un teléfono (legibilidad del texto sobre el fondo, gráficos, modo horizontal y fuente grande).
