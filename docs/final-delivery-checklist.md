# Cierre de entrega HappyBee · 01-12-2026

## Listo
- MVP Flutter: autenticación, perfiles, panel, guía de 120 s, historial y evidencia opcional.
- Material gráfico: icono, manual de marca, seis capturas, cuatro promocionales, imagen destacada, textos y maqueta.
- APK release: `build/app/outputs/flutter-apk/app-release.apk` (50,6 MB), instalado en emulador Android API 37; el estudiante confirmó inicio de sesión.
- AAB firmado: `build/app/outputs/bundle/release/app-release.aab` (52,9 MB); verificado con `jarsigner` (`jar verified`).
- Archivo de fuentes `lib_happybee.zip` y paquete documental de Moodle preparados en el proyecto.

## Pendiente antes de subir
1. Completar/adjuntar las evidencias pendientes en `tasks/test-plan.md`: P-03 login inválido, P-05 persistencia tras reabrir, P-08 permiso denegado y P-10 acceso cruzado.
2. Revisar P-04 edición de perfil y adjuntar comprobante de Firestore si está disponible.
3. Decidir con el docente cómo presentar P-07: se probó con webcam en AVD y Storage Emulator; no se realizó la prueba en teléfono físico y Storage de producción no está verificado.
4. Completar el correo de contacto de `docs/privacy-policy-demo.md` y personalizar/firmar la bitácora.
5. Configurar nombre/correo local de Git y un remoto GitHub; crear el historial/release sin subir `android/key.properties`, el keystore, `tmp/` ni `firebase-export-*`.
6. Subir al Moodle el paquete de documentación, `lib_happybee.zip`, `app-release.apk`, `app-release.aab`, capturas y bitácora.

## Ubicación de paquetes Android
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`
- Firma propia fuera del repositorio: `C:\Users\migue\happybee-upload-key.jks`

No adjuntar el keystore ni las contraseñas.
