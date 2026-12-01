# HappyBee

MVP Android en Flutter para apoyar a niños de 7 a 12 años con una rutina guiada de higiene bucal y permitir al apoderado revisar sus registros.

## Funciones implementadas

- Registro, inicio y cierre de sesión del apoderado con Firebase Authentication.
- Creación, consulta y edición del perfil infantil en Cloud Firestore.
- Sesión guiada de 120 segundos, dividida en cuatro zonas, con opción de finalizar antes.
- Captura opcional con el plugin `camera` durante una sesión activa.
- Registro de sesiones e historial por perfil infantil.
- Evidencia JPEG opcional mediante Firebase Storage; la subida se validó en Firebase Local Emulator Suite. Firestore conserva la ruta privada.
- Reglas de Firestore y Storage para limitar el acceso a la cuenta propietaria.

## Estado para la entrega (01-12-2026)

El APK release se generó, instaló en el emulador Medium Phone API 37 y el estudiante confirmó que pudo iniciar sesión. El AAB release también se generó y verificó con `jarsigner` (`jar verified`). Los archivos están en `build/app/outputs/flutter-apk/app-release.apk` y `build/app/outputs/bundle/release/app-release.aab`.

Authentication, perfiles, sesiones, historial y subida de evidencia se probaron manualmente. Las pruebas de Auth/Firestore/Storage para la cámara se hicieron con Firebase Local Emulator Suite; el Storage de producción no está verificado. La prueba de cámara física se omitió por disponibilidad, según decisión del estudiante; la cámara se había probado con webcam en AVD.

El material de marca y Play Store está en `assets/brand/` y `assets/play_store/`. Las capturas de evidencia están en `screenshots/`. Los ZIP de entrega se preparan fuera del árbol del proyecto para no duplicar aquí esos recursos. `tasks/test-plan.md` distingue confirmaciones previas de casos aún no ejecutados.

Pendientes de cierre: completar P-03, P-05, P-08 y P-10 con evidencia; revisar P-04; agregar la firma personal a la bitácora de Moodle; completar el correo de contacto de la política demo si se requiere; confirmar que Moodle registra la actividad como entregada. La cámara física se omitió y Storage de producción no se validó.

## Ejecutar con Firebase Emulator Suite

En PowerShell, abre una terminal en la raíz del proyecto. Inicia Authentication, Firestore y Storage en una terminal y déjala abierta:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
New-Item -ItemType Directory -Force .\emulator-data | Out-Null
firebase.cmd emulators:start --only auth,firestore,storage --project demo-happybee --export-on-exit=.\emulator-data
```

La primera vez inicia sin `--import`; al cerrar normalmente, Firebase exporta los datos a `emulator-data`. En las siguientes sesiones puedes añadir `--import=.\emulator-data` para recuperarlos.

Inicia el AVD desde Android Studio. En una segunda terminal ejecuta `flutter devices`, copia el identificador del emulador y reemplaza `emulator-5554`:

```powershell
flutter pub get
flutter run -d emulator-5554 --dart-define=USE_FIREBASE_EMULATORS=true --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2
```

La interfaz de Emulator Suite está en `http://127.0.0.1:4100`. Selecciona el bucket configurado `happybee-de09e.firebasestorage.app` en Storage. Para un teléfono USB, configura `adb reverse` en los puertos 9099, 8080 y 9199 y usa `FIREBASE_EMULATOR_HOST=127.0.0.1`.

Si no se define `USE_FIREBASE_EMULATORS=true`, la aplicación usa la configuración Firebase cliente de `lib/firebase_options.dart`.

## Compilación Android

```powershell
flutter build apk --release
flutter build appbundle --release
```

El proyecto quedó configurado para firmar release con el keystore propio ubicado fuera del repositorio y descrito por `android/key.properties`. El AAB de entrega ya se generó y su firma se verificó con `jarsigner` (`jar verified`). No publiques el keystore ni sus contraseñas. Si clonas el proyecto en otro equipo, vuelve a crear `android/key.properties` localmente usando tu copia segura del keystore.

Para preparar la firma en Windows, genera el keystore fuera del repositorio. `keytool` solicitará las contraseñas en la terminal; no las compartas en el chat ni en Git:

```powershell
& "$env:JAVA_HOME\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\happybee-upload-key.jks" -alias happybee -keyalg RSA -keysize 2048 -validity 10000 -storetype JKS
Copy-Item android\key.properties.example android\key.properties
```

Edita `android/key.properties` con la ruta absoluta del keystore, el alias `happybee` y las contraseñas que escribiste en `keytool`. Ese archivo y el keystore están excluidos de Git. La configuración Gradle detiene una compilación release si el archivo está incompleto o no encuentra la clave.

## Estructura del repositorio

- `requirements.md`: alcance funcional seleccionado.
- `specs/`: especificaciones y criterios de aceptación.
- `tasks/`: plan de implementación y matriz de pruebas.
- `docs/`: instalación, arquitectura, modelo de datos y manual.
- `assets/brand/`: guía inicial de identidad visual.
- `assets/icon/`: fuente vectorial, ícono PNG y primer plano adaptativo de Android.
- `assets/play_store/`: ícono 512 × 512 para la ficha de tienda.
- `lib/`: código Flutter organizado por funcionalidad.
- `firestore.rules`, `storage.rules`: reglas de acceso.

Usa nombres y datos ficticios. No recopiles ni almacenes fotos reales de menores para la demostración.
