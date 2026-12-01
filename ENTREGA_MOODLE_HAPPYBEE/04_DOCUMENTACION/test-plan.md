# Plan de pruebas y evidencias

**Versión:** 1.0 · **Actualizado:** 01-12-2026

Los estados “confirmado por el estudiante” reflejan pruebas comunicadas durante el desarrollo; no equivalen a un video o captura adjunta. P-12 sí tiene captura local. No se marcan como aprobados los casos no ejecutados. Usar únicamente datos ficticios.

| ID | Escenario | Resultado esperado | Estado / evidencia |
|---|---|---|---|
| P-01 | Registro válido | Cuenta creada en Firebase Authentication. | Confirmado por el estudiante en pruebas anteriores; adjuntar captura de Auth si está disponible. |
| P-02 | Login válido | Acceso al panel del usuario autorizado. | Aprobado: login en APK release confirmado; `screenshots/apk-release-login.png`. |
| P-03 | Login inválido | Acceso rechazado con mensaje comprensible. | Pendiente de evidencia verificable. |
| P-04 | Crear/editar perfil | Datos guardados y recuperados desde Firestore. | Creación confirmada por el estudiante; falta adjuntar evidencia de edición/recuperación. |
| P-05 | Cerrar/reabrir app | Sesión y datos persistidos correctamente. | Pendiente de una prueba documentada tras cerrar y reabrir. |
| P-06 | Iniciar cepillado | Temporizador y guía por zonas comienzan. | Completa e incompleta confirmadas por el estudiante; capturas de pantalla en `screenshots/02_rutina.jpg`. |
| P-07 | Cámara activa | Foto durante sesión tras aviso, consentimiento y permiso. | Parcial: se probó webcam en AVD y Storage Emulator local; cámara física omitida y Storage de producción no validado. |
| P-08 | Permiso denegado o cámara no disponible | Sesión termina/guarda sin evidencia. | Pendiente de prueba y evidencia específica. |
| P-09 | Finalizar sesión | Fecha/hora, duración, estado y perfil se guardan una vez. | Guardado de sesiones confirmado por el estudiante en Firestore Emulator; adjuntar documento/captura de consola. |
| P-10 | Acceso con otra cuenta | Reglas deniegan datos ajenos en Firestore y Storage. | Pendiente de prueba cruzada controlada y evidencia. |
| P-11 | Consultar panel/historial | Se muestran los registros del perfil autorizado. | Confirmado por el estudiante; capturas en `screenshots/01_inicio.jpg`, `03_historial.jpg` y `apk-release-login.png`. |
| P-12 | Instalar APK release | APK instala y abre en Android. | Aprobado: instalado en Medium Phone API 37; login exitoso; `screenshots/apk-release-login.png`. |

## Registro de ejecución

- Dispositivo de P-12: Medium Phone API 37 (Android 17), emulador.
- APK: `build/app/outputs/flutter-apk/app-release.apk`, 50,6 MB.
- AAB: `build/app/outputs/bundle/release/app-release.aab`, 52,9 MB; firma verificada (`jar verified`).
- Evidencia guardada: `screenshots/apk-release-login.png`.
- P-07 se probó en AVD con webcam y Firebase Emulator Suite local; no se afirma que sea cámara de un Android físico ni Storage de producción.

Antes de marcar como aprobados los demás casos, guarda evidencia verificable en esta carpeta.
