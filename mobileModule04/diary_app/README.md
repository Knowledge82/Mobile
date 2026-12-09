# diary_app

Diario con inicio de sesión mediante Google o GitHub y almacenamiento de las entradas en Cloud
Firestore (Piscine Mobile, módulo 04: «Auth and Database»). Un solo proyecto para los dos
ejercicios: ex00 (página de inicio de sesión) y ex01 (perfil: lista, creación, lectura y borrado
de entradas). El proyecto continúa en el módulo 05.

## Cómo está organizado el código

    lib/
      main.dart                  único sitio donde se crean los servicios reales; sin Firebase -> pantalla con instrucciones
      app.dart, app_services.dart   MaterialApp y el paquete de dependencias (auth, diary, now)
      config.dart                límites de longitud y tiempo de espera del servidor
      firebase_options.dart      MARCADOR: lo sustituye el comando flutterfire configure (no es secreto, se sube al repositorio)
      models/                    AppUser, DiaryEntry/EntryDraft, Feeling (se guarda por su nombre)
      services/                  interfaces AuthService y DiaryRepository, sus implementaciones con Firebase, entry_mapper
      ui/                        login_page, sign_in_page, profile_page, new_entry_dialog, entry_dialog, setup_error_page ...
    firestore.rules             reglas de seguridad (se publican en la consola de Firebase)
    assets/images/leaves.jpg    follaje para la primera pantalla (lo dibuja tools/make_leaves.py)
    test/                       dobles de los servicios + tests de pantallas, errores de inicio de sesión y del traductor de entradas

Las entradas están en la ruta `users/{uid}/entries/{id}` con los campos `email`, `date` (timestamp),
`title`, `feeling` (nombre del valor: `satisfied`...) y `content`.

## Primera ejecución (resumido)

    cd ~/Projects/Mobile/mobileModule04/diary_app
    flutter create --platforms=android --project-name diary_app .
    cd ~/Projects/Mobile
    PERMISSIONS=INTERNET tools/patch_android_manifest.sh mobileModule04/diary_app/android/app/src/main/AndroidManifest.xml
    tools/set_android_min_sdk.sh mobileModule04/diary_app/android/app/build.gradle.kts
    cd mobileModule04/diary_app
    # nube: proyecto de Firebase, inicio de sesión con Google y GitHub, base Firestore, reglas, SHA-1
    flutterfire configure
    flutter pub get && flutter analyze && flutter test
    flutter run -d <dispositivo>

Sin `flutterfire configure` la aplicación arranca y muestra la pantalla «Firebase is not configured».
Los tests no dependen de la nube: se ejecutan con dobles de los servicios.

Todo está escrito **sin haberlo ejecutado** (en el entorno de preparación no había Flutter y pub.dev
no estaba accesible): la configuración de la nube, el inicio de sesión y el funcionamiento sin red
hay que comprobarlos en un teléfono.
