# Bitácora de trabajo · HappyBee (borrador para revisar)

**Estudiante:** [completar]  
**Módulo:** CP-430-0 Desarrollo de Aplicaciones Móviles  
**Fecha de entrega:** 01-12-2026

> Revisa y personaliza este borrador para que represente tu experiencia y puedas explicar cada decisión en la interrogación.

## Objetivo
Desarrollar un MVP Android con Flutter que permita al apoderado iniciar sesión, administrar un perfil infantil y registrar una rutina guiada de cepillado de aproximadamente dos minutos.

## Trabajo realizado
1. Revisé la pauta y definí el alcance funcional en `requirements.md`, especificaciones, plan de implementación y plan de pruebas.
2. Configuré Flutter, Android Studio y Firebase; desarrollé registro e inicio de sesión, perfiles, panel, guía de cuatro zonas e historial.
3. Integré la cámara opcional y la subida de imágenes a Storage Emulator, junto con el registro de sesiones en Firestore.
4. Preparé icono, guía de marca, capturas, imagen destacada, piezas promocionales y textos de ficha.
5. Generé el APK release y el AAB firmado; instalé el APK en el emulador Android API 37 e inicié sesión.

## Dificultades y soluciones
- La instalación del NDK falló inicialmente; se instaló la versión requerida desde Android SDK Manager.
- En PowerShell algunos comandos necesitaban invocar el archivo `.cmd` por la política de scripts.
- El teléfono/emulador necesitó conectarse a los emuladores Firebase mediante el host correcto y, para USB, `adb reverse`.
- Storage rechazó una subida por configuración de bucket/reglas; la demostración se corrigió y se validó en Firebase Local Emulator Suite.
- La firma de distribución requirió crear un keystore propio, configurar `android/key.properties` y verificar el AAB con `jarsigner` (`jar verified`).

## Competencias desarrolladas
Diseño de interfaces con widgets Flutter; lógica del temporizador y estado de sesión; integración de Authentication, Firestore y Storage; manejo opcional de cámara y permisos; uso de Android Studio y emuladores; preparación de paquetes Android.

## Validación y limitaciones
El estudiante confirmó pruebas de registro/login, creación de perfiles, sesiones completas e incompletas, cámara mediante webcam en el emulador y guardado en Storage Emulator. El APK release se instaló y permitió iniciar sesión. No se hizo la prueba con cámara de un teléfono físico; Storage de producción y los casos de permiso denegado y acceso cruzado requieren evidencia o quedan pendientes.

## Uso de herramientas y recursos externos
Se utilizó ChatGPT/Codex para orientación paso a paso, revisar errores, preparar borradores de documentación y crear material gráfico. El estudiante debe declarar con precisión qué código revisó/adaptó y qué decisiones puede explicar. Recursos de Flutter, Firebase y paquetes se deben consignar con sus licencias o enlaces en la entrega final si el docente lo solicita.

## Reflexión personal (completar con tus palabras)
- ¿Qué parte del proyecto puedes explicar con mayor seguridad?
- ¿Qué error te costó más resolver y cómo lo diagnosticastes?
- ¿Qué cambiarías con más tiempo?
- ¿Qué aprendiste sobre Firebase y la separación entre emulador local y producción?

**Declaración de autoría y firma:** [completar personalmente; no firmar hasta revisar la declaración del docente].
