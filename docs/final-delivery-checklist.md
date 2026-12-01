# Cierre de entrega HappyBee · 01-12-2026

## Entregables preparados
- Repositorio GitHub con código Flutter y documentación SDD; Release `v1.0.0` con APK y AAB.
- APK release instalado en emulador Android API 37; inicio de sesión comprobado.
- AAB firmado y verificado con `jarsigner` (`jar verified`).
- Manual básico de marca, logo, icono 512 × 512, feature graphic 1024 × 500, ficha comercial y seis capturas reales anonimizadas.
- El paquete de Moodle se conserva fuera de la raíz del proyecto para evitar duplicar assets y documentación en el repositorio.

## Pruebas pendientes y limitaciones
- P-03: login inválido; P-05: persistencia al cerrar y reabrir; P-08: permiso de cámara denegado; P-10: acceso cruzado entre cuentas: falta evidencia.
- P-04: falta adjuntar evidencia de edición y recuperación del perfil.
- La cámara se probó con webcam en AVD; la prueba con cámara física se omitió. Firebase Storage de producción no está validado; la carga se comprobó con Firebase Local Emulator Suite.
- La bitácora personalizada debe llevar la firma personal del estudiante. La política de privacidad incluida es una demo y conserva un campo de contacto pendiente.
- Confirmar en Moodle que la actividad aparece como entregada para calificación. El ZIP, de menos de 20 MB, contiene código comprimido, evidencias y documentación; APK y AAB están en el Release de GitHub.

## Ubicación local de los paquetes Android
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

No adjuntar el keystore ni `android/key.properties`.
