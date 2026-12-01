# HappyBee

HappyBee es un MVP académico para Android que guía a niños de 7 a 12 años en una rutina de higiene bucal de dos minutos y permite a su apoderado revisar los perfiles y registros de sesión.

## Funcionalidades

- Registro e inicio de sesión del apoderado.
- Creación y edición de perfiles infantiles.
- Rutina guiada de 120 segundos, organizada en cuatro zonas de cepillado.
- Historial de sesiones completas e incompletas.
- Captura opcional de evidencia durante una sesión.

## Tecnologías

- Flutter y Dart.
- Firebase Authentication para cuentas.
- Cloud Firestore para perfiles, sesiones e historial.
- Firebase Storage para evidencia fotográfica.
- `camera` para el acceso a la cámara en Android.

## Requisitos

- Flutter SDK y extensiones Flutter/Dart para VS Code.
- Android Studio con Android SDK, Platform-Tools y un dispositivo o emulador Android.
- JDK 17, incluido en Android Studio.
- Node.js y Firebase CLI cuando se utilice Firebase Local Emulator Suite.

## Instalación y ejecución

```bash
git clone https://github.com/Miguelinho1012/Happybee.git
cd Happybee
flutter pub get
flutter run
```

La aplicación usa la configuración cliente de Firebase en `lib/firebase_options.dart`. Para configurar un proyecto Firebase, levantar los emuladores locales o ejecutar pruebas en Android, consulta [docs/installation.md](docs/installation.md).

## Firebase y estado de validación

Authentication, Firestore y la carga de imágenes se probaron durante el desarrollo con Firebase Local Emulator Suite. La cámara se demostró con la webcam del computador conectada al AVD. No se realizó la prueba con cámara física y la carga a Firebase Storage de producción no se validó. Usa datos ficticios; no ingreses información ni fotos reales de menores.

La matriz de pruebas y sus evidencias están en [tasks/test-plan.md](tasks/test-plan.md).

## Compilación Android

```bash
flutter build apk --release
flutter build appbundle --release
```

La firma release requiere un keystore propio y `android/key.properties`, que se mantienen fuera del repositorio. Consulta [docs/installation.md](docs/installation.md) para la configuración de desarrollo y firma. El [Release v1.0.0](https://github.com/Miguelinho1012/Happybee/releases/tag/v1.0.0) contiene el APK y el AAB publicados para esta entrega.

## Estructura

- `lib/`: aplicación Flutter organizada por funcionalidades.
- `assets/brand/`: identidad visual y guía de marca.
- `assets/play_store/`: icono, capturas y material gráfico.
- `docs/`: instalación, arquitectura, modelo de datos y manual.
- `specs/`: requisitos y criterios por funcionalidad.
- `tasks/`: planificación y matriz de pruebas.
- `firestore.rules` y `storage.rules`: reglas de acceso de Firebase.
