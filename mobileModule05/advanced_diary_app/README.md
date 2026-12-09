# advanced_diary_app

Diario con perfil estadístico y calendario (Piscine Mobile, módulo 05: «Manage Data and Display»).
Un solo proyecto para los dos ejercicios: ex00 (perfil: nombre, salir, últimas 2 entradas, total
de entradas, porcentajes por estado de ánimo, nueva entrada) y ex01 (agenda: calendario y entradas
del día elegido).

El proyecto continúa [diary_app](../../mobileModule04/diary_app) del módulo 04 (el enunciado pide
copiarlo en una carpeta nueva). El inicio de sesión con Google y GitHub, la base Firestore y las
reglas de seguridad siguen igual (la misma base, las mismas `firestore.rules`); han cambiado las pantallas.

## Qué hay de nuevo respecto al módulo 04

    lib/
      logic/                     lógica pura, sin Flutter ni base de datos
        diary_stats.dart           últimas entradas, porcentajes (método del mayor resto), entradas del día
        calendar_math.dart         cuadrícula del mes, desplazamiento de meses, días del mes
      ui/
        home_page.dart             carcasa: UNA sola suscripción a las entradas, guardián, barra inferior con dos pestañas
        profile_page.dart          pestaña «Perfil» (antes: lista de todas las entradas)
        agenda_page.dart           pestaña «Agenda»
        month_calendar.dart        calendario mensual propio (no usamos table_calendar)
        diary_actions.dart         crear / leer / borrar, comunes a las dos pestañas
        entry_tile.dart            fila de entrada, común a las dos pestañas
    test/                        + diary_stats_test, calendar_math_test, month_calendar_test, agenda_page_test;
                                   profile_page_test reescrito

Las entradas siguen en la ruta `users/{uid}/entries/{id}` (`email`, `date`, `title`, `feeling`, `content`).

## Primera ejecución (resumido)

    cd ~/Projects/Mobile/mobileModule05/advanced_diary_app
    flutter create --platforms=android --project-name advanced_diary_app .
    cd ~/Projects/Mobile
    PERMISSIONS=INTERNET tools/patch_android_manifest.sh mobileModule05/advanced_diary_app/android/app/src/main/AndroidManifest.xml
    tools/set_android_min_sdk.sh mobileModule05/advanced_diary_app/android/app/build.gradle.kts
    cd mobileModule05/advanced_diary_app
    flutterfire configure           # EL MISMO proyecto de Firebase; se añade una app Android NUEVA (otro applicationId)
    # en la consola de Firebase: SHA-1 para la nueva app Android
    flutter pub get && flutter analyze && flutter test
    flutter run -d <dispositivo>

**No copies `lib/firebase_options.dart` del módulo 04:** contiene el identificador de la app Android
`diary_app`, y este proyecto tiene otro nombre de paquete, así que el inicio de sesión con Google no funcionaría.

Todo está escrito **sin haberlo ejecutado** (en el entorno de preparación no había Flutter y pub.dev
no estaba accesible).
