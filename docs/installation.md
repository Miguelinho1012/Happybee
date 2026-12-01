# Instalación del entorno de desarrollo

**Entorno de trabajo (30-11-2026):** Windows con VS Code, Flutter/Dart, Android Studio y Android SDK, Git, Node.js/Firebase CLI. El JDK de Android Studio se encuentra en `C:\Program Files\Android\Android Studio\jbr`. En PowerShell puede ser necesario invocar `firebase.cmd` para evitar la política de ejecución de `firebase.ps1`.

## 1. Programas necesarios en el equipo

1. Flutter SDK estable y extensiones Flutter/Dart de VS Code.
2. Android Studio con Android SDK, Platform-Tools, Command-line Tools, NDK indicado por Gradle y Android Emulator.
3. Git y Node.js/npm para Firebase CLI.
4. JDK 17 de Android Studio.
5. AVD Android para desarrollar la interfaz; teléfono físico recomendado para demostrar la cámara requerida por la pauta.

No se instala el SDK Flutter dentro del repositorio. Es herramienta de desarrollo del equipo. Las extensiones también se instalan en VS Code, no en el proyecto.

## 2. Comprobación

Reinicia VS Code/Terminal tras añadir Flutter al PATH; en la terminal PowerShell ejecuta:

```powershell
flutter --version
dart --version
flutter doctor -v
flutter doctor --android-licenses
flutter devices
```

Acepta las licencias Android cuando se soliciten. Android Studio necesita tener descargados los componentes SDK que indique `flutter doctor`.

## 3. Crear la aplicación

Abre esta carpeta de proyecto en VS Code y, desde su terminal:

```powershell
flutter create --project-name happybee .
flutter pub get
```

## 4. Dependencias Flutter del proyecto

Añadir solo cuando el proyecto Flutter exista:

```powershell
flutter pub add firebase_core firebase_auth cloud_firestore firebase_storage camera
```

| Paquete | Uso |
|---|---|
| `firebase_core` | Inicializar Firebase. |
| `firebase_auth` | Registro, login y logout. |
| `cloud_firestore` | Perfil infantil, sesiones e historial. |
| `firebase_storage` | Guardar fotografía opcional y privada. |
| `camera` | Cámara real durante la sesión. |

La interfaz/estado se implementará con widgets Flutter y `ChangeNotifier`/`ValueNotifier` de Dart inicialmente, evitando agregar estado de terceros sin necesidad. `flutter_lints` y `flutter_test` vienen como dependencias de desarrollo del proyecto generado.

## 5. Firebase y configuración Android

Firebase CLI está instalado en el entorno. Si se reinstala, instala Node.js LTS y Firebase CLI:

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

Dentro de la carpeta del proyecto:

```powershell
flutterfire configure
```

Elige el proyecto Firebase y Android. Luego habilita correo/contraseña en Authentication, crea Firestore y Storage en modo de prueba solo durante el desarrollo; antes de demostrar, publica reglas restrictivas. Revisa los requisitos de Storage y facturación vigentes en Firebase Console antes de habilitar el servicio.

Para desplegar las reglas, desde la raíz del proyecto inicializa los productos de Firebase cuando Firebase CLI lo solicite:

```powershell
firebase init firestore storage
firebase deploy --only firestore:rules,storage
```

Comprueba que `firebase use` apunta al proyecto de demostración correcto antes de publicar reglas.

## 6. Emuladores, AVD y cámara

En PowerShell, desde la raíz del proyecto, configura Java e inicia una sola instancia de Firebase Emulator Suite:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
New-Item -ItemType Directory -Force .\emulator-data | Out-Null
firebase.cmd emulators:start --only auth,firestore,storage --project demo-happybee --export-on-exit=.\emulator-data
```

En la primera ejecución no uses `--import`. Cuando cierres normalmente, los datos se exportan a `emulator-data`; en sesiones posteriores agrega `--import=.\emulator-data` al comando para recuperarlos.

Deja esa terminal abierta. Inicia el AVD desde Android Studio Device Manager. Para conectarlo con Firebase en el PC:

```powershell
flutter devices
flutter run -d emulator-5554 --dart-define=USE_FIREBASE_EMULATORS=true --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2
```

Reemplaza `emulator-5554` por el identificador que muestre `flutter devices`. `10.0.2.2` conecta el AVD al loopback del PC. Para un teléfono USB, usa `adb reverse` en los puertos 9099, 8080 y 9199, y `FIREBASE_EMULATOR_HOST=127.0.0.1`.

En Device Manager edita el AVD → **Show Advanced Settings** → **Camera**. Selecciona `Webcam0` para la cámara trasera y `Webcam0` o `Emulated` para la frontal. El AVD puede usar la webcam del PC, pero la pauta pide evidencia de la cámara Android real; repite esa demostración en un teléfono si está disponible.

## 7. Firma del paquete release

El keystore debe quedar fuera del repositorio. En PowerShell, crea uno con `keytool` y el alias `happybee`:

```powershell
& "$env:JAVA_HOME\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\happybee-upload-key.jks" -alias happybee -keyalg RSA -keysize 2048 -validity 10000 -storetype JKS
Copy-Item android\key.properties.example android\key.properties
```

Completa `android/key.properties` localmente con la ruta absoluta y las contraseñas. No las envíes por chat ni las subas a Git. Luego compila:

```powershell
flutter build apk --release
flutter build appbundle --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`. AAB: `build/app/outputs/bundle/release/app-release.aab`. Si todavía no existe `android/key.properties`, Gradle permite compilar con la clave debug, pero esa compilación no reemplaza el AAB firmado con el keystore propio.

## 8. Solución si Gradle no encuentra el NDK

La configuración Android generada para este proyecto solicita NDK `28.2.13676358`. Si Gradle indica que no pudo instalarlo, abre Android Studio → **Tools → SDK Manager → SDK Tools**, activa **Show Package Details**, expande **NDK (Side by side)** y selecciona exactamente `28.2.13676358`. Pulsa **Apply/OK** y completa la instalación/licencia. Android Studio instala las versiones lado a lado dentro de la carpeta `ndk` del Android SDK.

Después vuelve a la raíz del proyecto y ejecuta:

```powershell
flutter clean
flutter pub get
flutter run
```

## 9. Archivos privados

El `.gitignore` de Flutter debe excluir secretos locales y firmas. Mantén cualquier archivo de servicio privado y el keystore fuera del repositorio. `firebase_options.dart` contiene identificadores de configuración cliente, pero no una contraseña; confirma las reglas y controles de Firebase antes de subir código.

Fuentes oficiales de instalación/configuración enlazadas en la conversación: Flutter para VS Code, configuración Android de Flutter, Firebase para Flutter y Firebase CLI.
